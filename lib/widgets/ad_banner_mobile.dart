import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../data/plano_atual.dart';

// IDs de TESTE do Google. Troque pelos reais só na versão de lançamento.
const _unidadeAndroid = 'ca-app-pub-3940256099942544/6300978111';
const _unidadeIos = 'ca-app-pub-3940256099942544/2934735716';

bool get _suportado =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

/// Inicia o SDK de anúncios. Não faz nada fora do Android e do iOS.
Future<void> iniciarAnuncios() async {
  if (!_suportado) return;
  try {
    await MobileAds.instance.initialize();
  } catch (_) {
    // sem anúncios, o app continua normal
  }
}

/// Banner fixo de 320 x 50. Se o anúncio não carregar, não ocupa espaço.
class AdBanner extends StatefulWidget {
  const AdBanner({super.key});

  @override
  State<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends State<AdBanner> {
  BannerAd? _banner;
  bool _carregado = false;

  @override
  void initState() {
    super.initState();
    if (!_suportado) return;
    PlanoAtual.premium.addListener(_planoMudou);
    _iniciar();
  }

  /// Só pede anúncio depois de saber o plano: quem é Premium não vê banner.
  Future<void> _iniciar() async {
    await PlanoAtual.carregar();
    if (mounted) _planoMudou();
  }

  void _planoMudou() {
    if (PlanoAtual.premium.value) {
      _descartar();
    } else if (_banner == null) {
      _criar();
    }
  }

  void _criar() {
    _banner = BannerAd(
      adUnitId: defaultTargetPlatform == TargetPlatform.android
      ? _unidadeAndroid
      : _unidadeIos,  
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _carregado = true);
        },
        onAdFailedToLoad: (ad, erro) {
          ad.dispose();
          if (mounted) {
            setState(() {
              _banner = null;
              _carregado = false;
            });
          }
        },
      ),
    )..load();
  }

  void _descartar() {
    _banner?.dispose();
    if (mounted) {
      setState(() {
        _banner = null;
        _carregado = false;
      });
    }
  }

  @override
  void dispose() {
    if (_suportado) PlanoAtual.premium.removeListener(_planoMudou);
    _banner?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final banner = _banner;
    if (banner == null || !_carregado) return const SizedBox.shrink();
    return SizedBox(
      width: banner.size.width.toDouble(),
      height: banner.size.height.toDouble(),
      child: AdWidget(ad: banner),
    );
  }
}
