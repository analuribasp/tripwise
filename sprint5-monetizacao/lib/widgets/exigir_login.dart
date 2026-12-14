import 'package:flutter/material.dart';

import '../app_routes.dart';
import '../data/session.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'primary_button.dart';
import 'tw_widgets.dart';

/// Modo visitante: o app abre sem login e só pede a conta quando a ação é
/// pessoal (favoritar, salvar viagem, ver perfil...).
bool get ehVisitante => Session.usuarioId == null;

/// Se já há login, devolve true. Se não, mostra o convite para entrar ou criar
/// a conta e devolve true só quando a pessoa termina logada.
Future<bool> exigirLogin(BuildContext context, {required String motivo}) async {
  if (!ehVisitante) return true;
  final escolha = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: AppColors.offWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 22, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ENTRE PARA CONTINUAR', style: AppText.display(26)),
            const SizedBox(height: 6),
            Text(
              motivo,
              style: const TextStyle(
                fontSize: 14,
                height: 1.4,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: 'Entrar',
              onPressed: () => Navigator.pop(ctx, 'entrar'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.pop(ctx, 'cadastro'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.azulMarinho,
                minimumSize: const Size.fromHeight(48),
                side: const BorderSide(color: AppColors.bordaInput),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Criar conta'),
            ),
            Center(
              child: TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Agora não'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  if (escolha == null || !context.mounted) return false;
  await Navigator.of(context).pushNamed(
    escolha == 'entrar' ? AppRoutes.login : AppRoutes.signup,
    arguments: true,
  );
  return !ehVisitante;
}

/// Cartão de convite para telas inteiras que precisam de conta.
class ConviteLogin extends StatelessWidget {
  final String titulo;
  final String texto;
  final IconData icon;

  /// Chamado quando a pessoa termina logada, para a tela se atualizar.
  final VoidCallback? onLogado;

  const ConviteLogin({
    super.key,
    required this.titulo,
    required this.texto,
    this.icon = Icons.luggage_outlined,
    this.onLogado,
  });

  Future<void> _ir(BuildContext context, String rota) async {
    await Navigator.of(context).pushNamed(rota, arguments: true);
    if (!ehVisitante && context.mounted) onLogado?.call();
  }

  @override
  Widget build(BuildContext context) {
    return TwCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Icon(icon, size: 36, color: AppColors.coral),
          const SizedBox(height: 8),
          Text(
            titulo.toUpperCase(),
            textAlign: TextAlign.center,
            style: AppText.display(24),
          ),
          const SizedBox(height: 4),
          Text(
            texto,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          PrimaryButton(
            label: 'Entrar',
            onPressed: () => _ir(context, AppRoutes.login),
          ),
          TextButton(
            onPressed: () => _ir(context, AppRoutes.signup),
            child: const Text(
              'Criar conta',
              style: TextStyle(
                color: AppColors.coralEscuro,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
