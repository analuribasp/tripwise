
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tripwise/screens/signup_screen.dart';

Future<void> abrirCadastro(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    const MaterialApp(
      home: SignupScreen(),
    ),
  );

  await tester.pumpAndSettle();
}

Future<void> rolarAte(
  WidgetTester tester,
  Finder elemento,
) async {
  await tester.scrollUntilVisible(
    elemento,
    300,
    scrollable: find.byType(Scrollable).first,
  );
}

Future<void> tocarCriarConta(WidgetTester tester) async {
  final botao = find.text('Criar conta');

  await rolarAte(tester, botao);

  expect(botao, findsOneWidget);

  await tester.tap(botao);
  await tester.pumpAndSettle();
}

void main() {
  group('Tela de cadastro', () {
    testWidgets('exibe os campos e estilos de viajante', (tester) async {
      await abrirCadastro(tester);

      expect(find.text('CRIE SUA CONTA'), findsOneWidget);
      expect(find.text('Nome completo'), findsOneWidget);
      expect(find.text('E-mail'), findsOneWidget);
      expect(find.text('Cidade de origem'), findsOneWidget);
      expect(find.text('Senha'), findsOneWidget);
      expect(find.text('Confirmar'), findsOneWidget);

      expect(find.byType(TextFormField), findsNWidgets(5));

      await rolarAte(tester, find.text('Natureza'));

      expect(find.text('Aventureiro'), findsOneWidget);
      expect(find.text('Relax'), findsOneWidget);
      expect(find.text('Cultural'), findsOneWidget);
      expect(find.text('Gastronômico'), findsOneWidget);
      expect(find.text('Econômico'), findsOneWidget);
      expect(find.text('Natureza'), findsOneWidget);
    });

    testWidgets('impede cadastro com campos obrigatórios vazios', (
      tester,
    ) async {
      await abrirCadastro(tester);

      await tocarCriarConta(tester);

      expect(find.text('Informe seu nome'), findsOneWidget);
      expect(find.text('E-mail inválido'), findsOneWidget);
      expect(find.text('Mínimo 6 caracteres'), findsOneWidget);
    });

    testWidgets('valida formato do e-mail e tamanho da senha', (
      tester,
    ) async {
      await abrirCadastro(tester);

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'Marina Costa',
      );

      await tester.enterText(
        find.byType(TextFormField).at(1),
        'email-invalido',
      );

      await tester.enterText(
        find.byType(TextFormField).at(2),
        'Belo Horizonte',
      );

      await tester.enterText(
        find.byType(TextFormField).at(3),
        '123',
      );

      await tester.enterText(
        find.byType(TextFormField).at(4),
        '123',
      );

      await tocarCriarConta(tester);

      expect(find.text('E-mail inválido'), findsOneWidget);
      expect(find.text('Mínimo 6 caracteres'), findsOneWidget);
    });

    testWidgets('impede cadastro quando as senhas são diferentes', (
      tester,
    ) async {
      await abrirCadastro(tester);

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'Marina Costa',
      );

      await tester.enterText(
        find.byType(TextFormField).at(1),
        'marina@email.com',
      );

      await tester.enterText(
        find.byType(TextFormField).at(2),
        'Belo Horizonte',
      );

      await tester.enterText(
        find.byType(TextFormField).at(3),
        '123456',
      );

      await tester.enterText(
        find.byType(TextFormField).at(4),
        '654321',
      );

      await tocarCriarConta(tester);

      expect(find.text('Senhas diferentes'), findsOneWidget);
    });
  });
}
