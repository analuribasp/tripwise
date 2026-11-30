
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tripwise/models/trip_preferences.dart';
import 'package:tripwise/screens/preferences_screen.dart';

void main() {
  Widget criarTela({
    required void Function(Object? argumentos) aoAbrirMatch,
  }) {
    return MaterialApp(
      home: const PreferencesScreen(),
      onGenerateRoute: (settings) {
        if (settings.name == '/match') {
          aoAbrirMatch(settings.arguments);

          return MaterialPageRoute(
            builder: (_) => const Scaffold(
              body: Text('Resultado carregado'),
            ),
          );
        }

        return null;
      },
    );
  }

  group('Tela de preferências do Travel Match', () {
    testWidgets('exibe as preferências iniciais', (tester) async {
      await tester.pumpWidget(
        criarTela(aoAbrirMatch: (_) {}),
      );

      expect(find.text('Belo Horizonte'), findsOneWidget);
      expect(find.text('R\$ 2.500'), findsOneWidget);
      expect(find.text('5 dias'), findsOneWidget);
      expect(find.text('2 pessoas'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Economia'),
        300,
        scrollable: find.byType(Scrollable).first,
      );

      expect(find.text('Praia'), findsOneWidget);
      expect(find.text('Economia'), findsOneWidget);
    });

    testWidgets(
        'altera orçamento, duração e quantidade de viajantes',
        (tester) async {
      await tester.pumpWidget(
        criarTela(aoAbrirMatch: (_) {}),
      );

      await tester.tap(find.byTooltip('Aumentar orçamento'));
      await tester.tap(find.byTooltip('Diminuir dias'));
      await tester.tap(find.byTooltip('Aumentar pessoas'));

      await tester.pumpAndSettle();

      expect(find.text('R\$ 2.750'), findsOneWidget);
      expect(find.text('4 dias'), findsOneWidget);
      expect(find.text('3 pessoas'), findsOneWidget);
    });

    testWidgets('respeita os limites mínimos dos controles',
        (tester) async {
      await tester.pumpWidget(
        criarTela(aoAbrirMatch: (_) {}),
      );

      for (var i = 0; i < 8; i++) {
        await tester.tap(find.byTooltip('Diminuir orçamento'));
      }

      for (var i = 0; i < 5; i++) {
        await tester.tap(find.byTooltip('Diminuir dias'));
      }

      await tester.tap(find.byTooltip('Diminuir pessoas'));

      await tester.pumpAndSettle();

      expect(find.text('R\$ 500'), findsOneWidget);
      expect(find.text('1 dias'), findsOneWidget);
      expect(find.text('1 pessoa'), findsOneWidget);
    });

    testWidgets('envia as preferências selecionadas para o resultado',
        (tester) async {
      Object? argumentosRecebidos;

      await tester.pumpWidget(
        criarTela(
          aoAbrirMatch: (argumentos) {
            argumentosRecebidos = argumentos;
          },
        ),
      );

      await tester.scrollUntilVisible(
        find.text('Montanha'),
        300,
        scrollable: find.byType(Scrollable).first,
      );

      await tester.tap(find.text('Montanha'));

      await tester.scrollUntilVisible(
        find.text('Conforto'),
        300,
        scrollable: find.byType(Scrollable).first,
      );

      await tester.tap(find.text('Conforto'));

      await tester.tap(find.byTooltip('Aumentar orçamento'));
      await tester.tap(find.byTooltip('Aumentar pessoas'));

      await tester.ensureVisible(
        find.text('Encontrar meu match'),
      );

      await tester.tap(find.text('Encontrar meu match'));
      await tester.pumpAndSettle();

      expect(find.text('Resultado carregado'), findsOneWidget);
      expect(argumentosRecebidos, isA<TripPreferences>());

      final preferencias = argumentosRecebidos as TripPreferences;

      expect(preferencias.tipo, 'Montanha');
      expect(preferencias.prioridade, 'Conforto');
      expect(preferencias.orcamento, 2750);
      expect(preferencias.pessoas, 3);
      expect(preferencias.origem, 'Belo Horizonte');
      expect(preferencias.dias, 5);
    });
  });
}
