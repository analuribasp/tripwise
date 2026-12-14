import 'package:flutter/widgets.dart';

/// Versão para a web: o plugin de anúncios só existe no Android e no iOS.
Future<void> iniciarAnuncios() async {}

class AdBanner extends StatelessWidget {
  const AdBanner({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
