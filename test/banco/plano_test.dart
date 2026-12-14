import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:tripwise/data/database_helper.dart';
import 'package:tripwise/data/destino_repository.dart';
import 'package:tripwise/data/plano_repository.dart';
import 'package:tripwise/data/schema.dart';
import 'package:tripwise/data/usuario_repository.dart';
import 'package:tripwise/data/viagem_repository.dart';
import 'package:tripwise/models/viagem.dart';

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

  test('banco novo já nasce na versão 2, com a coluna plano', () async {
    final db = await DatabaseHelper.db();
    final colunas = await db.rawQuery('PRAGMA table_info(usuarios)');
    expect(colunas.map((c) => c['name']), contains('plano'));
    final versao = await db.rawQuery('PRAGMA user_version');
    expect(versao.first['user_version'], 2);
  });

  test('banco da versão 1 é migrado sem perder usuários', () async {
    final pasta = Directory.systemTemp.createTempSync('tripwise_migracao');
    addTearDown(() async {
    await DatabaseHelper.fechar();
    if (await pasta.exists()) {
      await pasta.delete(recursive: true);
    }
    });
    final caminho = '${pasta.path}/v1.db';

    final antigo = await databaseFactory.openDatabase(
      caminho,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) async {
          for (final comando in schemaV1) {
            await db.execute(comando);
          }
          await db.insert('usuarios', {
            'nome': 'Ana Antiga',
            'email': 'antiga@x.com',
            'senha_hash': 'x'
          });
        },
      ),
    );
    await antigo.close();

    DatabaseHelper.caminhoPersonalizado = caminho;
    final db = await DatabaseHelper.db();

    final colunas = await db.rawQuery('PRAGMA table_info(usuarios)');
    expect(colunas.map((c) => c['name']), contains('plano'));
    final versao = await db.rawQuery('PRAGMA user_version');
    expect(versao.first['user_version'], 2);
    final usuario = (await db.query('usuarios')).single;
    expect(usuario['nome'], 'Ana Antiga');
    expect(usuario['plano'], 'gratis');
  });

  test('todo usuário começa no plano grátis e pode virar premium', () async {
    final id = await UsuarioRepository.cadastrar(
        nome: 'Marina Costa', email: 'plano@x.com', senha: '123456');

    expect(await PlanoRepository.planoDe(id), 'gratis');
    expect((await UsuarioRepository.buscarPorId(id))!.isPremium, false);

    await PlanoRepository.definir(id, PlanoRepository.premium);
    expect(await PlanoRepository.isPremium(id), true);
    expect((await UsuarioRepository.buscarPorId(id))!.isPremium, true);

    await PlanoRepository.definir(id, PlanoRepository.gratis);
    expect(await PlanoRepository.isPremium(id), false);
  });

  test('plano inexistente é recusado', () async {
    final id = await UsuarioRepository.cadastrar(
        nome: 'Marina Costa', email: 'invalido@x.com', senha: '123456');

    expect(() => PlanoRepository.definir(id, 'ouro'), throwsArgumentError);
    expect(await PlanoRepository.planoDe(id), 'gratis');
  });

  test('o plano grátis guarda 3 viagens; o premium não tem limite', () async {
    final id = await UsuarioRepository.cadastrar(
        nome: 'Marina Costa', email: 'limite@x.com', senha: '123456');
    final destino = (await DestinoRepository.listar()).first;

    Future<void> salvarViagem(int n) => ViagemRepository.criar(
          Viagem(
            usuarioId: id,
            destinoId: destino.id,
            dataIda: DateTime(2027, 1, 10 + n),
            dataVolta: DateTime(2027, 1, 12 + n),
            pessoas: 2,
            orcamento: 2500,
            custoEstimado: 2000,
            matchPercent: 90,
            status: 'Planejada',
          ),
          destino,
        );

    for (var n = 0; n < PlanoRepository.limiteViagensGratis; n++) {
      expect(await PlanoRepository.podeSalvarViagem(id), true);
      await salvarViagem(n);
    }

    expect(await PlanoRepository.contarViagens(id), 3);
    expect(await PlanoRepository.podeSalvarViagem(id), false);

    await PlanoRepository.definir(id, PlanoRepository.premium);
    expect(await PlanoRepository.podeSalvarViagem(id), true);
  });
}
