
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tripwise/models/destination.dart';
import 'package:tripwise/screens/trip_form_screen.dart';

void main() {
  late Destination destino;
  late MatchResult match;

  setUp(() {
    destino = const Destination(
      id: 1,
      name: 'Gramado',
      state: 'RS',
      categorias: ['Natureza'],
      travelInfo: 'Avião',
      description: 'Destino de teste',
      highlight: 'Paisagens bonitas',
      matchBase: 90,
      costs: [
        CostItem('Hospedagem', 200, 'noite'),
        CostItem('Alimentação', 50, 'pessoa_dia'),
      ],
    );

    match = MatchResult(
      destino: destino,
      percent: 90,
      custo: 1000,
      orcamento: 2500,
      dias: 5,
      pessoas: 2,
      motivos: const ['Natureza'],
    );
  });

  Future<void> abrirFormulario(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1000, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: TripFormScreen(
          args: TripFormArgs.nova(match),
        ),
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

  Finder campoPorHint(String hint) {
    return find.byWidgetPredicate(
      (widget) =>
          widget is TextField &&
          widget.decoration?.hintText == hint,
    );
  }

  group('Formulário de planejamento de viagem', () {
    testWidgets('exibe destino e dados iniciais', (tester) async {
      await abrirFormulario(tester);

      expect(find.text('GRAMADO'), findsOneWidget);
      expect(find.text('Ida'), findsOneWidget);
      expect(find.text('Volta'), findsOneWidget);
      expect(find.text('Viajantes'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('Salvar viagem'), findsOneWidget);
    });

    testWidgets('permite aumentar e diminuir viajantes', (tester) async {
      await abrirFormulario(tester);

      expect(find.text('2'), findsOneWidget);

      await tester.tap(find.byTooltip('Mais pessoas'));
      await tester.pumpAndSettle();

      expect(find.text('3'), findsOneWidget);

      await tester.tap(find.byTooltip('Menos pessoas'));
      await tester.pumpAndSettle();

      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('impede diminuir viajantes para menos de uma pessoa',
        (tester) async {
      await abrirFormulario(tester);

      await tester.tap(find.byTooltip('Menos pessoas'));
      await tester.pumpAndSettle();

      expect(find.text('1'), findsOneWidget);

      final botao = find.descendant(
        of: find.byTooltip('Menos pessoas'),
        matching: find.byType(InkWell),
      );

      expect(tester.widget<InkWell>(botao).onTap, isNull);
    });

    testWidgets('exibe as opções de status', (tester) async {
      await abrirFormulario(tester);

      await rolarAte(tester, find.text('Planejada'));

      expect(find.text('Planejada'), findsOneWidget);
      expect(find.text('Confirmada'), findsOneWidget);
      expect(find.text('Concluída'), findsOneWidget);
    });

    testWidgets('permite selecionar outro status', (tester) async {
      await abrirFormulario(tester);

      await rolarAte(tester, find.text('Confirmada'));
      await tester.tap(find.text('Confirmada'));
      await tester.pumpAndSettle();

      final semanticas = find.ancestor(
        of: find.text('Confirmada'),
        matching: find.byType(Semantics),
    );

  expect(
    semanticas.evaluate().any((element) {
      final widget = element.widget as Semantics;
      return widget.properties.selected == true;
    }),
    isTrue,
  );
});

    testWidgets('exibe orçamento e observações', (tester) async {
      await abrirFormulario(tester);

      final orcamento = campoPorHint('Ex.: 2500');
      await rolarAte(tester, orcamento);

      expect(orcamento, findsOneWidget);

      expect(
        campoPorHint('Ex.: reservar pousada perto da praia'),
        findsOneWidget,
      );
    });

    testWidgets('valida orçamento maior que zero', (tester) async {
      await abrirFormulario(tester);

      final orcamento = campoPorHint('Ex.: 2500');
      await rolarAte(tester, orcamento);

      await tester.enterText(orcamento, '0');
      await tester.pumpAndSettle();

      await rolarAte(tester, find.text('Salvar viagem'));
      await tester.tap(find.text('Salvar viagem'));
      await tester.pumpAndSettle();

      expect(
        find.text('Informe um valor maior que zero'),
        findsOneWidget,
      );
    });

    testWidgets('limita observações a 300 caracteres', (tester) async {
      await abrirFormulario(tester);

      final observacoes =
          campoPorHint('Ex.: reservar pousada perto da praia');

      await rolarAte(tester, observacoes);

      final campo = tester.widget<TextField>(observacoes);

      expect(campo.maxLength, 300);
    });
  });
}
