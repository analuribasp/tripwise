
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:tripwise/data/database_helper.dart';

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
    DatabaseHelper.caminhoPersonalizado = null;
  });

  test('impede viagem com usuário inexistente', () async {
    final db = await DatabaseHelper.db();

    await expectLater(
      db.insert('viagens', {
        'usuario_id': 99999,
        'destino_id': 1,
        'data_ida': '2026-12-10',
        'data_volta': '2026-12-15',
        'pessoas': 2,
        'orcamento': 2500,
        'custo_estimado': 2000,
        'match_percent': 90,
      }),
      throwsA(isA<DatabaseException>()),
    );
  });

  test('impede viagem com destino inexistente', () async {
    final db = await DatabaseHelper.db();
    final usuarioId = await db.insert('usuarios', {
      'nome': 'Teste',
      'email': 'teste@email.com',
      'senha_hash': 'hash',
    });

    await expectLater(
      db.insert('viagens', {
        'usuario_id': usuarioId,
        'destino_id': 99999,
        'data_ida': '2026-12-10',
        'data_volta': '2026-12-15',
        'pessoas': 2,
        'orcamento': 2500,
        'custo_estimado': 2000,
        'match_percent': 90,
      }),
      throwsA(isA<DatabaseException>()),
    );
  });

  test('impede viagem com zero pessoas', () async {
    final db = await DatabaseHelper.db();
    final usuarioId = await db.insert('usuarios', {
      'nome': 'Teste',
      'email': 'teste@email.com',
      'senha_hash': 'hash',
    });

    await expectLater(
      db.insert('viagens', {
        'usuario_id': usuarioId,
        'destino_id': 1,
        'data_ida': '2026-12-10',
        'data_volta': '2026-12-15',
        'pessoas': 0,
        'orcamento': 2500,
        'custo_estimado': 2000,
        'match_percent': 90,
      }),
      throwsA(isA<DatabaseException>()),
    );
  });

  test('impede item de roteiro com dia zero', () async {
    final db = await DatabaseHelper.db();
    final usuarioId = await db.insert('usuarios', {
      'nome': 'Teste',
      'email': 'teste@email.com',
      'senha_hash': 'hash',
    });

    final viagemId = await db.insert('viagens', {
      'usuario_id': usuarioId,
      'destino_id': 1,
      'data_ida': '2026-12-10',
      'data_volta': '2026-12-15',
      'pessoas': 2,
      'orcamento': 2500,
      'custo_estimado': 2000,
      'match_percent': 90,
    });

    await expectLater(
      db.insert('roteiro_itens', {
        'viagem_id': viagemId,
        'dia': 0,
        'titulo': 'Passeio inválido',
      }),
      throwsA(isA<DatabaseException>()),
    );
  });

  test('impede item de roteiro com viagem inexistente', () async {
    final db = await DatabaseHelper.db();

    await expectLater(
      db.insert('roteiro_itens', {
        'viagem_id': 99999,
        'dia': 1,
        'titulo': 'Passeio',
      }),
      throwsA(isA<DatabaseException>()),
    );
  });

  test('impede status inválido na viagem', () async {
    final db = await DatabaseHelper.db();
    final usuarioId = await db.insert('usuarios', {
      'nome': 'Teste',
      'email': 'teste@email.com',
      'senha_hash': 'hash',
    });

    await expectLater(
      db.insert('viagens', {
        'usuario_id': usuarioId,
        'destino_id': 1,
        'data_ida': '2026-12-10',
        'data_volta': '2026-12-15',
        'pessoas': 2,
        'orcamento': 2500,
        'custo_estimado': 2000,
        'match_percent': 90,
        'status': 'Cancelada',
      }),
      throwsA(isA<DatabaseException>()),
    );
  });

  test('impede valor negativo nos custos do destino', () async {
    final db = await DatabaseHelper.db();

    await expectLater(
      db.insert('custos_destino', {
        'destino_id': 1,
        'item': 'Custo inválido',
        'valor': -10,
        'unidade': 'pessoa',
      }),
      throwsA(isA<DatabaseException>()),
    );
  });
}
