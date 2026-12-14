import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:tripwise/app_routes.dart';
import 'package:tripwise/data/session.dart';
import 'package:tripwise/models/destination.dart';
import 'package:tripwise/screens/destination_detail_screen.dart';
import 'package:tripwise/screens/home_screen.dart';
import 'package:tripwise/screens/login_screen.dart';
import 'package:tripwise/screens/my_trips_screen.dart';
import 'package:tripwise/widgets/exigir_login.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Session.sair();
  });

  Future<void> telaDeCelular(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  // O detalhe do destino precisa de mais largura: a fonte de teste é mais
  // larga que a real.
  Future<void> telaGrande(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1000, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Finder noConvite(String texto) => find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text(texto),
      );

  Widget app(Widget tela) =>
      MaterialApp(home: tela, onGenerateRoute: AppRoutes.onGenerateRoute);

  MatchResult umMatch() {
    const destino = Destination(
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
    return const MatchResult(
      destino: destino,
      percent: 90,
      custo: 1000,
      orcamento: 2500,
      dias: 5,
      pessoas: 2,
      motivos: ['Natureza'],
    );
  }

  testWidgets('a Home abre como visitante e convida a criar conta', (
    tester,
  ) async {
    await telaDeCelular(tester);
    await tester.pumpWidget(app(const HomeScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Visitante'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('SALVE SUAS VIAGENS'), 300);
    expect(find.text('SALVE SUAS VIAGENS'), findsOneWidget);
  });

  testWidgets('favoritos e perfil pedem conta ao visitante', (tester) async {
    await telaDeCelular(tester);
    await tester.pumpWidget(app(const HomeScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Meus favoritos'));
    await tester.pumpAndSettle();
    expect(find.text('ENTRE PARA CONTINUAR'), findsOneWidget);
    expect(noConvite('Entrar'), findsOneWidget);
    expect(noConvite('Criar conta'), findsOneWidget);

    await tester.tap(find.text('Agora não'));
    await tester.pumpAndSettle();
    expect(find.text('ENTRE PARA CONTINUAR'), findsNothing);

    await tester.tap(find.byTooltip('Meu perfil'));
    await tester.pumpAndSettle();
    expect(find.text('ENTRE PARA CONTINUAR'), findsOneWidget);
  });

  testWidgets('Entrar, no convite, abre o login', (tester) async {
    await telaDeCelular(tester);
    await tester.pumpWidget(app(const HomeScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Meus favoritos'));
    await tester.pumpAndSettle();
    await tester.tap(noConvite('Entrar'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('Minhas viagens mostra o convite ao visitante', (tester) async {
    await telaDeCelular(tester);
    await tester.pumpWidget(app(const MyTripsScreen()));
    await tester.pumpAndSettle();

    expect(find.text('MODO VISITANTE'), findsOneWidget);
    expect(find.text('SALVE SUAS VIAGENS'), findsOneWidget);
  });

  testWidgets('salvar o destino pede a conta ao visitante', (tester) async {
    await telaGrande(tester);
    await tester.pumpWidget(app(DestinationDetailScreen(match: umMatch())));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Salvar destino'));
    await tester.pumpAndSettle();

    expect(find.text('ENTRE PARA CONTINUAR'), findsOneWidget);
    expect(
      find.text('Entre para guardar destinos nos favoritos.'),
      findsOneWidget,
    );
  });

  testWidgets('planejar a viagem pede a conta ao visitante', (tester) async {
    await telaGrande(tester);
    await tester.pumpWidget(app(DestinationDetailScreen(match: umMatch())));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Planejar esta viagem'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Planejar esta viagem'));
    await tester.pumpAndSettle();

    expect(find.text('ENTRE PARA CONTINUAR'), findsOneWidget);
  });

  testWidgets('com a sessão ativa não aparece convite nenhum', (tester) async {
    await tester.runAsync(() => Session.entrar(1));
    bool? liberado;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async => liberado = await exigirLogin(
              context,
              motivo: 'Teste de convite',
            ),
            child: const Text('Tentar'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Tentar'));
    await tester.pumpAndSettle();

    expect(liberado, true);
    expect(find.text('ENTRE PARA CONTINUAR'), findsNothing);
    await tester.runAsync(Session.sair);
  });
}
