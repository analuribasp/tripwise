import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/tw_widgets.dart';

const _responsavel = 'Equipe TripWise (Ana Luiza Ribas, Ana Paula Lopes, Débora Lino e Thiago Bahia), projeto acadêmico da PUC Minas';
const _contato = 'analuribasp@gmail.com';

/// Termos de uso e política de privacidade, abertos pelo checkbox do cadastro.
/// O mesmo texto está em docs/privacidade.html (a versão pública).
class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  static const _versao = 'Versão 1.1 · atualizada em 14 de dezembro de 2026';

  static const _termos = [
    _Secao(
      '1. Aceite',
      [
        'Ao criar a conta no TripWise você declara que leu e aceita estes Termos de Uso e a Política de Privacidade. Se não concordar, não use o aplicativo.'
      ],
    ),
    _Secao(
      '2. O que é o TripWise',
      [
        'O TripWise é um aplicativo acadêmico de recomendação e planejamento de viagens, desenvolvido por estudantes da PUC Minas na disciplina Projeto Integrado I (Desenvolvimento Móvel). Ele sugere destinos a partir do seu perfil, período e orçamento, estima custos e monta um roteiro.',
        'As notas de compatibilidade e os custos mostrados são estimativas calculadas por regras do aplicativo, com valores de referência. Não são oferta, cotação nem garantia de preço, disponibilidade ou resultado. Confirme valores e condições antes de comprar qualquer serviço.'
      ],
    ),
    _Secao(
      '3. Sua conta',
      [],
      itens: [
        'Informe dados verdadeiros e mantenha sua senha em sigilo. Você é responsável pelo uso da sua conta.',
        'Você pode editar seus dados, alterar a senha e excluir a conta a qualquer momento pelo Perfil.',
        'No momento não existe recuperação de senha para quem não está logado.',
      ],
    ),
    _Secao(
      '4. Uso adequado',
      [
        'Use o aplicativo de forma lícita e de boa-fé. Não tente burlar, copiar de forma indevida ou prejudicar o funcionamento do aplicativo.'
      ],
    ),
    _Secao(
      '5. Anúncios e links de parceiros',
      [
        'O aplicativo pode exibir anúncios e links de parceiros (hospedagem, passagens e passeios). Eles são sempre identificados, como anúncio, patrocinado ou link de parceiro. O TripWise não controla nem se responsabiliza por sites, produtos ou serviços de terceiros.'
      ],
    ),
    _Secao(
      '6. Propriedade intelectual',
      [
        'O nome, a marca, o visual e o código do TripWise pertencem à equipe do projeto. Você pode usar o aplicativo para fins pessoais, sem copiar ou redistribuir seu conteúdo.'
      ],
    ),
    _Secao(
      '7. Limitação de responsabilidade',
      [
        'Por ser um projeto acadêmico, o aplicativo é oferecido no estado em que se encontra, sem garantia de disponibilidade contínua. Na medida permitida pela lei, a equipe não responde por decisões de viagem tomadas com base nas estimativas do aplicativo.'
      ],
    ),
    _Secao(
      '8. Alterações e lei aplicável',
      [
        'Estes termos podem ser atualizados, e a data da versão vigente fica no topo da página. Eles são regidos pela legislação brasileira. Dúvidas: $_contato.'
      ],
    ),
  ];

  static const _privacidade = [
    _Secao(
      '1. Quem somos e a quem se aplica',
      [
        'Esta política explica quais dados o TripWise trata e quais são os seus direitos, conforme a Lei Geral de Proteção de Dados (Lei nº 13.709/2018, LGPD).'
      ],
      itens: [
        'Responsável pelo tratamento: $_responsavel.',
        'Contato para assuntos de privacidade: $_contato.',
      ],
    ),
    _Secao(
      '2. Dados que o aplicativo guarda',
      [],
      itens: [
        'Conta: nome, e-mail, cidade de origem e estilos de viajante.',
        'Senha: guardada apenas como hash (um resumo criptográfico), nunca em texto puro.',
        'Buscas: respostas do questionário, como origem, orçamento, duração, número de viajantes, tipo de viagem e prioridade.',
        'Planejamento: favoritos, viagens, datas, observações, roteiro e atividades.',
        'Sessão: um identificador do usuário logado, para manter o login ao reabrir o aplicativo.',
      ],
    ),
    _Secao(
      '3. Onde ficam os dados',
      [
        'Todos os dados acima ficam gravados no próprio aparelho, no banco do aplicativo. O TripWise não tem servidor próprio e não envia esses dados pela internet. Se você desinstalar o aplicativo ou limpar os dados dele, tudo é apagado e não é possível recuperar.'
      ],
    ),
    _Secao(
      '4. Para que usamos e por quê',
      [],
      itens: [
        'Prestar o serviço que você pediu: recomendar destinos, estimar custos e organizar suas viagens (execução do serviço, art. 7º, V, da LGPD).',
        'Exibir anúncios personalizados, quando houver, somente se você consentir (art. 7º, I, da LGPD).',
      ],
    ),
    _Secao(
      '5. Anúncios (Google AdMob)',
      [
        'Versões do aplicativo podem exibir anúncios do Google AdMob. Nesse caso, o SDK do Google pode coletar e usar o identificador de publicidade do aparelho, o endereço IP, informações do dispositivo e dados de interação com os anúncios para exibi-los e medir resultados. Isso segue a política do Google para parceiros: policies.google.com/technologies/partner-sites.',
        'O TripWise não envia ao serviço de anúncios os dados da sua conta nem das suas viagens. Você pode limitar a personalização de anúncios nas configurações do aparelho (no Android, em Google, Anúncios). Na versão de demonstração do projeto são usados apenas anúncios de teste.'
      ],
    ),
    _Secao(
      '6. Compartilhamento',
      [
        'Não vendemos dados. O conteúdo da sua conta não é compartilhado com terceiros, exceto o que é descrito neste item e no item de anúncios. Ao usar o botão de compartilhar viagem, o destino, a UF, a duração e a descrição do destino são enviados, por sua escolha, ao aplicativo que você selecionar, que segue a própria política de privacidade. Observações, datas, custos e roteiro não são incluídos.'
      ],
    ),
    _Secao(
      '7. Seus direitos',
      [
        'A LGPD garante a você, entre outros direitos:',
        'Para exercer qualquer direito, use o próprio aplicativo ou fale com $_contato.'
      ],
      itens: [
        'confirmar que tratamos seus dados e ter acesso a eles;',
        'corrigir dados incompletos ou desatualizados (pela tela Perfil);',
        'eliminar seus dados: a opção Excluir minha conta, no Perfil, apaga do aparelho a conta e tudo o que depende dela;',
        'saber com quem os dados são compartilhados e revogar um consentimento dado;',
        'reclamar à Autoridade Nacional de Proteção de Dados (gov.br/anpd).',
      ],
    ),
    _Secao(
      '8. Segurança e retenção',
      [
        'Como os dados ficam no seu aparelho, proteja-o com bloqueio de tela. Guardamos as informações enquanto a conta existir. Adotamos medidas razoáveis de segurança, mas nenhum sistema é totalmente livre de riscos.'
      ],
    ),
    _Secao(
      '9. Crianças',
      [
        'O TripWise não é direcionado a crianças. Menores de idade devem usar o aplicativo com a orientação de um responsável.'
      ],
    ),
    _Secao(
      '10. Alterações desta política',
      [
        'Podemos atualizar esta política. A data da versão vigente fica no topo, e mudanças relevantes serão avisadas no aplicativo.'
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          children: [
            Row(
              children: [
                TwBackButton(onPressed: () => Navigator.of(context).pop()),
                const SizedBox(width: 14),
                Expanded(
                  child:
                      Text('TERMOS E PRIVACIDADE', style: AppText.display(32)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Eyebrow(_versao),
            const SizedBox(height: 16),
            _Parte('TERMOS DE USO', _termos),
            const SizedBox(height: 10),
            _Parte('POLÍTICA DE PRIVACIDADE', _privacidade),
          ],
        ),
      ),
    );
  }
}

class _Secao {
  final String titulo;
  final List<String> paragrafos;
  final List<String> itens;

  const _Secao(this.titulo, this.paragrafos, {this.itens = const []});
}

class _Parte extends StatelessWidget {
  final String titulo;
  final List<_Secao> secoes;

  const _Parte(this.titulo, this.secoes);

  @override
  Widget build(BuildContext context) {
    const corpo =
        TextStyle(fontSize: 14, height: 1.5, color: AppColors.azulMarinho);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(titulo, style: AppText.display(26)),
        const SizedBox(height: 8),
        for (final s in secoes) ...[
          TwCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.titulo,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.azulMarinho,
                  ),
                ),
                for (final p in s.paragrafos) ...[
                  const SizedBox(height: 6),
                  Text(p, style: corpo),
                ],
                for (final i in s.itens) ...[
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('•  ', style: corpo),
                      Expanded(child: Text(i, style: corpo)),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}
