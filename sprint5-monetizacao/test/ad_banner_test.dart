import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tripwise/widgets/ad_banner.dart';

void main() {
  testWidgets('sem suporte a anúncios o banner não ocupa espaço', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: Center(child: AdBanner()))),
    );

    expect(find.byType(AdBanner), findsOneWidget);
    expect(tester.getSize(find.byType(AdBanner)), Size.zero);
  });

  test('iniciar os anúncios não quebra onde não há suporte', () async {
    await iniciarAnuncios();
  });
}
