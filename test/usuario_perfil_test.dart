
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:tripwise/data/database_helper.dart';
import 'package:tripwise/data/usuario_repository.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    await DatabaseHelper.fechar();
    DatabaseHelper.caminhoPersonalizado = inMemoryDatabasePath;
  });

  tearDown(() async {
    await DatabaseHelper.fechar();
  });

  group('Perfil do usuário', () {
    test('recupera os estilos cadastrados junto com o perfil', () async {
      final catalogo = await UsuarioRepository.listarEstilos();

      expect(catalogo.length, greaterThanOrEqualTo(2));

      final estilosSelecionados = [catalogo[0], catalogo[1]];

      final id = await UsuarioRepository.cadastrar(
        nome: 'Ana Paula',
        email: 'ana@email.com',
        senha: '123456',
        cidadeOrigem: 'Contagem',
        estilos: estilosSelecionados,
      );

      final usuario = await UsuarioRepository.buscarPorId(id);

      expect(usuario, isNotNull);
      expect(usuario!.nome, 'Ana Paula');
      expect(usuario.cidadeOrigem, 'Contagem');
      expect(usuario.estilos, estilosSelecionados);
    });

    test('atualiza os dados e substitui os estilos anteriores', () async {
      final catalogo = await UsuarioRepository.listarEstilos();

      expect(catalogo.length, greaterThanOrEqualTo(2));

      final id = await UsuarioRepository.cadastrar(
        nome: 'Ana',
        email: 'ana2@email.com',
        senha: '123456',
        cidadeOrigem: 'Belo Horizonte',
        estilos: [catalogo[0]],
      );

      await UsuarioRepository.atualizar(
        id,
        nome: 'Ana Paula',
        cidadeOrigem: 'Contagem',
        estilos: [catalogo[1]],
      );

      final usuario = await UsuarioRepository.buscarPorId(id);

      expect(usuario, isNotNull);
      expect(usuario!.nome, 'Ana Paula');
      expect(usuario.cidadeOrigem, 'Contagem');
      expect(usuario.estilos, [catalogo[1]]);
      expect(usuario.estilos, isNot(contains(catalogo[0])));
    });

    test('primeiroNome retorna somente o primeiro nome', () async {
      final id = await UsuarioRepository.cadastrar(
        nome: 'Ana Paula Lopes',
        email: 'ana3@email.com',
        senha: '123456',
      );

      final usuario = await UsuarioRepository.buscarPorId(id);

      expect(usuario!.primeiroNome, 'Ana');
    });
  });
}
