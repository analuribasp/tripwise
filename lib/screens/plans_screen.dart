import 'package:flutter/material.dart';

import '../data/plano_atual.dart';
import '../data/plano_repository.dart';
import '../data/session.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/primary_button.dart';
import '../widgets/tw_widgets.dart';

/// Planos Grátis e Premium. A assinatura é uma SIMULAÇÃO: grava o plano no
/// banco, mas não existe cobrança real.
class PlansScreen extends StatefulWidget {
  const PlansScreen({super.key});

  @override
  State<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends State<PlansScreen> {
  bool _carregando = true;
  bool _premium = false;
  int _viagens = 0;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    final id = Session.usuarioId;
    if (id == null) {
      if (mounted) setState(() => _carregando = false);
      return;
    }
    final premium = await PlanoRepository.isPremium(id);
    final viagens = await PlanoRepository.contarViagens(id);
    if (!mounted) return;
    setState(() {
      _premium = premium;
      _viagens = viagens;
      _carregando = false;
    });
  }

  Future<void> _trocarPlano(bool paraPremium) async {
    final id = Session.usuarioId;
    if (id == null) return;
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.offWhite,
        title: Text(
            paraPremium ? 'Assinar o Premium?' : 'Voltar ao plano Grátis?'),
        content: Text(paraPremium
            ? 'Esta é uma simulação para a demonstração: nenhuma cobrança será feita.'
            : 'Você volta a ter até ${PlanoRepository.limiteViagensGratis} viagens salvas e o banner de anúncios.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style:
                FilledButton.styleFrom(backgroundColor: AppColors.azulMarinho),
            child: Text(paraPremium ? 'Assinar' : 'Voltar'),
          ),
        ],
      ),
    );
    if (confirmou != true) return;
    await PlanoRepository.definir(
        id, paraPremium ? PlanoRepository.premium : PlanoRepository.gratis);
    await PlanoAtual.carregar();
    await _carregar();
    if (!mounted) return;
    mostrarAviso(
        context,
        paraPremium
            ? 'Premium ativado (simulação).'
            : 'Você voltou ao plano Grátis.');
  }

  @override
  Widget build(BuildContext context) {
    final limite = PlanoRepository.limiteViagensGratis;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          children: [
            Row(
              children: [
                TwBackButton(onPressed: () => Navigator.of(context).pop()),
                const SizedBox(width: 14),
                Expanded(child: Text('PLANOS', style: AppText.display(34))),
              ],
            ),
            const SizedBox(height: 6),
            const Eyebrow('Demonstração · nenhuma cobrança real'),
            const SizedBox(height: 16),
            if (_carregando)
              const Center(child: CircularProgressIndicator())
            else ...[
              TwCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _premium ? 'Seu plano: Premium' : 'Seu plano: Grátis',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.azulMarinho,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (_premium)
                      const Text(
                        'Viagens salvas ilimitadas e sem anúncios.',
                        style: TextStyle(
                            fontSize: 14, color: AppColors.textSecondary),
                      )
                    else ...[
                      Text(
                        'Viagens salvas: $_viagens de $limite',
                        style: const TextStyle(
                            fontSize: 14, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: (_viagens / limite).clamp(0.0, 1.0),
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(8),
                        color: AppColors.verdePetroleo,
                        backgroundColor: AppColors.creme,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _PlanoCard(
                titulo: 'GRÁTIS',
                preco: 'R\$ 0',
                itens: [
                  'Travel Match e estimativa de custo',
                  'Favoritos, roteiro e perfil',
                  'Até $limite viagens salvas ao mesmo tempo',
                  'Banner de anúncios',
                ],
                atual: !_premium,
              ),
              const SizedBox(height: 12),
              _PlanoCard(
                titulo: 'PREMIUM',
                preco: 'R\$ 9,90 por mês',
                detalhe: 'ou R\$ 59,90 por ano · valores de demonstração',
                itens: const [
                  'Tudo do plano Grátis',
                  'Viagens salvas ilimitadas',
                  'Sem anúncios',
                  'Em breve: comparar destinos e exportar o roteiro',
                ],
                atual: _premium,
                destaque: true,
              ),
              const SizedBox(height: 18),
              if (_premium)
                OutlinedButton(
                  onPressed: () => _trocarPlano(false),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.azulMarinho,
                    minimumSize: const Size.fromHeight(50),
                    side: const BorderSide(color: AppColors.bordaInput),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Voltar ao plano Grátis (simulado)'),
                )
              else
                PrimaryButton(
                  label: 'Assinar Premium',
                  onPressed: () => _trocarPlano(true),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PlanoCard extends StatelessWidget {
  final String titulo;
  final String preco;
  final String? detalhe;
  final List<String> itens;
  final bool atual;
  final bool destaque;

  const _PlanoCard({
    required this.titulo,
    required this.preco,
    required this.itens,
    required this.atual,
    this.detalhe,
    this.destaque = false,
  });

  @override
  Widget build(BuildContext context) {
    const corpo =
        TextStyle(fontSize: 14, height: 1.45, color: AppColors.azulMarinho);
    return TwCard(
      color: destaque ? AppColors.creme : AppColors.branco,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(titulo, style: AppText.display(28))),
              if (atual)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.amarelo,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'SEU PLANO',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.azulMarinho,
                    ),
                  ),
                ),
            ],
          ),
          Text(
            preco,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.verdePetroleo,
            ),
          ),
          if (detalhe != null)
            Text(detalhe!,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          for (final i in itens)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.check_rounded,
                      size: 18, color: AppColors.verdePetroleo),
                  const SizedBox(width: 6),
                  Expanded(child: Text(i, style: corpo)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
