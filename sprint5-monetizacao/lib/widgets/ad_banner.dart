// Escolhe a implementação certa: a web não tem o plugin de anúncios.
export 'ad_banner_stub.dart' if (dart.library.io) 'ad_banner_mobile.dart';
