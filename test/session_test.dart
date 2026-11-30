
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:tripwise/data/session.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Session.carregar();
  });

  group('Sessão do usuário', () {
    test('inicia sem usuário autenticado', () async {
      final resultado = await Session.carregar();

      expect(resultado, isNull);
      expect(Session.usuarioId, isNull);
    });

    test('entrar salva o usuário na sessão', () async {
      await Session.entrar(42);

      expect(Session.usuarioId, 42);

      final prefs = await SharedPreferences.getInstance();

      expect(prefs.getInt('usuario_id'), 42);
    });

    test('carregar recupera a sessão salva', () async {
      SharedPreferences.setMockInitialValues({
        'usuario_id': 15,
      });

      final resultado = await Session.carregar();

      expect(resultado, 15);
      expect(Session.usuarioId, 15);
    });

    test('sair encerra e remove a sessão salva', () async {
      await Session.entrar(42);

      await Session.sair();

      expect(Session.usuarioId, isNull);

      final prefs = await SharedPreferences.getInstance();

      expect(prefs.getInt('usuario_id'), isNull);
    });
  });
}
