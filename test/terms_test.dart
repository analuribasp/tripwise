import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tripwise/app_routes.dart';
import 'package:tripwise/screens/signup_screen.dart';
import 'package:tripwise/screens/terms_screen.dart';

void main() {
  testWidgets('a tela de termos traz as duas partes', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: TermsScreen()));

    expect(find.text('TERMOS DE USO'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('POLÍTICA DE PRIVACIDADE'), 400);
    expect(find.text('POLÍTICA DE PRIVACIDADE'), findsOneWidget);
  });

  testWidgets('o checkbox do cadastro abre os termos', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(
      home: SignupScreen(),
      onGenerateRoute: AppRoutes.onGenerateRoute,
    ));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.textContaining('termos de uso', findRichText: true),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tapOnText(find.textRange.ofSubstring('termos de uso'));
    await tester.pumpAndSettle();

    expect(find.byType(TermsScreen), findsOneWidget);
  });
}
