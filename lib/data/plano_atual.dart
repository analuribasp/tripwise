import 'package:flutter/foundation.dart';

import 'plano_repository.dart';
import 'session.dart';

/// Guarda se o usuário logado é Premium, para a interface reagir (por exemplo,
/// escondendo o banner de anúncios) sem consultar o banco a cada tela.
class PlanoAtual {
  PlanoAtual._();

  static final premium = ValueNotifier<bool>(false);

  static Future<void> carregar() async {
    final id = Session.usuarioId;
    premium.value = id != null && await PlanoRepository.isPremium(id);
  }
}
