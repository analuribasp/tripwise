
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:tripwise/data/database_helper.dart';
import 'package:tripwise/data/destino_repository.dart';
import 'package:tripwise/data/usuario_repository.dart';
import 'package:tripwise/data/viagem_repository.dart';
import 'package:tripwise/models/destination.dart';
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

  late int usuarioId;
  late Destination destino;

  setUp(() async {
    usuarioId = await UsuarioRepository.cadastrar(
      nome: 'Usuário Teste',
      email: 'viagem@email.com',
      senha: '123456',
    );

    final destinos = await DestinoRepository.listar();
    final base = destinos.first;

    destino = Destination(
      id: base.id,
      name: base.name,
      state: base.state,
      categorias: base.categorias,
      travelInfo: base.travelInfo,
      description: base.description,
      highlight: base.highlight,
      matchBase: base.matchBase,
      costs: base.costs,
      itinerary: const [
        DayPlan(1, 'Primeiro dia', 'Atividade do primeiro dia'),
        DayPlan(2, 'Segundo dia', 'Atividade do segundo dia'),
        DayPlan(3, 'Terceiro dia', 'Atividade do terceiro dia'),
      ],
    );
  });

  Viagem criarModeloViagem({
    required DateTime ida,
    int dias = 3,
    String status = 'Planejada',
  }) {
    return Viagem(
      usuarioId: usuarioId,
      destinoId: destino.id,
      dataIda: ida,
      dataVolta: ida.add(Duration(days: dias - 1)),
      pessoas: 2,
      orcamento: 3000,
      custoEstimado: 2500,
      matchPercent: 90,
      status: status,
    );
  }

  group('Regras de viagens e roteiros', () {
    test('lista as viagens em ordem de data de ida', () async {
      final dataBase = DateTime(2030, 1, 1);

      await ViagemRepository.criar(
        criarModeloViagem(ida: dataBase.add(const Duration(days: 30))),
        destino,
      );

      await ViagemRepository.criar(
        criarModeloViagem(ida: dataBase.add(const Duration(days: 10))),
        destino,
      );

      await ViagemRepository.criar(
        criarModeloViagem(ida: dataBase.add(const Duration(days: 20))),
        destino,
      );

      final viagens = await ViagemRepository.listar(usuarioId);

      expect(viagens, hasLength(3));
      expect(
        viagens.map((v) => v.dataIda).toList(),
        [
          dataBase.add(const Duration(days: 10)),
          dataBase.add(const Duration(days: 20)),
          dataBase.add(const Duration(days: 30)),
        ],
      );
    });

    test('próxima viagem ignora viagens concluídas', () async {
      final dataBase = DateTime(2030, 1, 1);

      await ViagemRepository.criar(
        criarModeloViagem(
          ida: dataBase,
          status: 'Concluída',
        ),
        destino,
      );

      final segundaData = dataBase.add(const Duration(days: 10));

      final idProxima = await ViagemRepository.criar(
        criarModeloViagem(ida: segundaData),
        destino,
      );

      await ViagemRepository.criar(
        criarModeloViagem(
          ida: dataBase.add(const Duration(days: 20)),
        ),
        destino,
      );

      final proxima = await ViagemRepository.proxima(usuarioId);

      expect(proxima, isNotNull);
      expect(proxima!.id, idProxima);
      expect(proxima.status, isNot('Concluída'));
    });

    test('roteiro automático respeita a duração da viagem', () async {
      final viagem = criarModeloViagem(
        ida: DateTime(2030, 5, 1),
        dias: 2,
      );

      final viagemId = await ViagemRepository.criar(viagem, destino);

      final itens = await ViagemRepository.listarItens(viagemId);

      expect(itens, hasLength(2));
      expect(itens[0].titulo, 'Primeiro dia');
      expect(itens[1].titulo, 'Segundo dia');
      expect(itens.any((item) => item.dia == 3), isFalse);
    });

    test('não retorna próxima viagem quando todas estão concluídas', () async {
      await ViagemRepository.criar(
        criarModeloViagem(
          ida: DateTime(2030, 6, 1),
          status: 'Concluída',
        ),
        destino,
      );

      final proxima = await ViagemRepository.proxima(usuarioId);

      expect(proxima, isNull);
    });
  });
}
