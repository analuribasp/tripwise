
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:tripwise/data/database_helper.dart';
import 'package:tripwise/data/destino_repository.dart';
import 'package:tripwise/data/usuario_repository.dart';
import 'package:tripwise/models/trip_preferences.dart';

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

  group('Histórico de buscas', () {
    test('salva uma busca e recupera suas preferências', () async {
      final usuarioId = await UsuarioRepository.cadastrar(
        nome: 'Teste',
        email: 'teste@email.com',
        senha: '123456',
      );

      const preferencias = TripPreferences(
        origem: 'Contagem',
        orcamento: 3000,
        dias: 7,
        pessoas: 2,
        tipo: 'Praia',
        prioridade: 'Economia',
      );

      await DestinoRepository.salvarBusca(usuarioId, preferencias);

      final resultado = await DestinoRepository.ultimaBusca(usuarioId);

      expect(resultado, isNotNull);
      expect(resultado!.origem, 'Contagem');
      expect(resultado.orcamento, 3000);
      expect(resultado.dias, 7);
      expect(resultado.pessoas, 2);
      expect(resultado.tipo, 'Praia');
      expect(resultado.prioridade, 'Economia');
    });

    test('recupera somente a busca mais recente', () async {
      final usuarioId = await UsuarioRepository.cadastrar(
        nome: 'Teste',
        email: 'teste@email.com',
        senha: '123456',
      );

      await DestinoRepository.salvarBusca(
        usuarioId,
        TripPreferences.initial(),
      );

      const novaBusca = TripPreferences(
        origem: 'Contagem',
        orcamento: 4000,
        dias: 10,
        pessoas: 3,
        tipo: 'Cultura',
        prioridade: 'Experiência',
      );

      await DestinoRepository.salvarBusca(usuarioId, novaBusca);

      final resultado = await DestinoRepository.ultimaBusca(usuarioId);

      expect(resultado!.origem, 'Contagem');
      expect(resultado.orcamento, 4000);
      expect(resultado.dias, 10);
      expect(resultado.tipo, 'Cultura');
    });
  });

  group('Destinos favoritos', () {
    test('adiciona e remove um destino dos favoritos', () async {
      final usuarioId = await UsuarioRepository.cadastrar(
        nome: 'Teste',
        email: 'teste@email.com',
        senha: '123456',
      );

      final destinos = await DestinoRepository.listar();
      final destinoId = destinos.first.id;

      expect(
        await DestinoRepository.isFavorito(usuarioId, destinoId),
        isFalse,
      );

      final adicionado =
          await DestinoRepository.alternarFavorito(usuarioId, destinoId);

      expect(adicionado, isTrue);
      expect(
        await DestinoRepository.isFavorito(usuarioId, destinoId),
        isTrue,
      );

      final removido =
          await DestinoRepository.alternarFavorito(usuarioId, destinoId);

      expect(removido, isFalse);
      expect(
        await DestinoRepository.isFavorito(usuarioId, destinoId),
        isFalse,
      );
    });

    test('favoritos são independentes entre usuários', () async {
      final usuario1 = await UsuarioRepository.cadastrar(
        nome: 'Usuário 1',
        email: 'usuario1@email.com',
        senha: '123456',
      );

      final usuario2 = await UsuarioRepository.cadastrar(
        nome: 'Usuário 2',
        email: 'usuario2@email.com',
        senha: '123456',
      );

      final destinos = await DestinoRepository.listar();
      final destinoId = destinos.first.id;

      await DestinoRepository.alternarFavorito(usuario1, destinoId);

      expect(
        await DestinoRepository.isFavorito(usuario1, destinoId),
        isTrue,
      );

      expect(
        await DestinoRepository.isFavorito(usuario2, destinoId),
        isFalse,
      );
    });
  });
}
