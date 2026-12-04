import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:tripwise/data/database_helper.dart';
import 'package:tripwise/data/plano_atual.dart';
import 'package:tripwise/data/session.dart';
import 'package:tripwise/data/usuario_repository.dart';
import 'package:tripwise/screens/plans_screen.dart';

/// A tela faz várias consultas seguidas ao banco; cada uma precisa de uma
/// espera real antes do próximo quadro.
Future<void> esperarBanco(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 80)),
    );
    await tester.pump();
  }
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  tearDown(() async {
    PlanoAtual.premium.value = false;
    await DatabaseHelper.fechar();
  });

  testWidgets('assinar o Premium (simulação) troca o plano', (tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      await DatabaseHelper.fechar();
      DatabaseHelper.caminhoPersonalizado = inMemoryDatabasePath;
      final id = await UsuarioRepository.cadastrar(
          nome: 'Marina Costa', email: 'tela@x.com', senha: '123456');
      await Session.entrar(id);
    });

    await tester.pumpWidget(const MaterialApp(home: PlansScreen()));
    await esperarBanco(tester);

    expect(find.text('Seu plano: Grátis'), findsOneWidget);
    expect(find.text('Viagens salvas: 0 de 3'), findsOneWidget);

    await tester.tap(find.text('Assinar Premium'));
    await tester.pumpAndSettle();
    expect(find.textContaining('nenhuma cobrança'), findsOneWidget);

    await tester.tap(find.text('Assinar'));
    await esperarBanco(tester);

    expect(find.text('Seu plano: Premium'), findsOneWidget);
    expect(PlanoAtual.premium.value, true);
    expect(find.text('Voltar ao plano Grátis (simulado)'), findsOneWidget);
  });
}
