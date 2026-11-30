
import 'package:flutter_test/flutter_test.dart';

import 'package:tripwise/models/viagem.dart';

void main() {
  group('Modelo de viagem', () {
    test('calcula a duração incluindo o dia de ida e o de volta', () {
      final viagem = Viagem(
        usuarioId: 1,
        destinoId: 1,
        dataIda: DateTime(2026, 12, 10),
        dataVolta: DateTime(2026, 12, 15),
        pessoas: 2,
        orcamento: 3000,
        custoEstimado: 2500,
        matchPercent: 90,
      );

      expect(viagem.dias, 6);
    });

    test('calcula um dia quando ida e volta acontecem na mesma data', () {
      final viagem = Viagem(
        usuarioId: 1,
        destinoId: 1,
        dataIda: DateTime(2026, 12, 10),
        dataVolta: DateTime(2026, 12, 10),
        pessoas: 1,
        orcamento: 1000,
        custoEstimado: 800,
        matchPercent: 85,
      );

      expect(viagem.dias, 1);
    });

    test('converte viagem para o formato de mapa do banco', () {
      final viagem = Viagem(
        usuarioId: 2,
        destinoId: 5,
        dataIda: DateTime(2026, 3, 5),
        dataVolta: DateTime(2026, 3, 9),
        pessoas: 3,
        orcamento: 4500,
        custoEstimado: 4000,
        matchPercent: 92,
        status: 'Confirmada',
        observacoes: 'Levar documentos',
      );

      final mapa = viagem.toMap();

      expect(mapa['usuario_id'], 2);
      expect(mapa['destino_id'], 5);
      expect(mapa['data_ida'], '2026-03-05');
      expect(mapa['data_volta'], '2026-03-09');
      expect(mapa['pessoas'], 3);
      expect(mapa['orcamento'], 4500);
      expect(mapa['custo_estimado'], 4000);
      expect(mapa['match_percent'], 92);
      expect(mapa['status'], 'Confirmada');
      expect(mapa['observacoes'], 'Levar documentos');
    });

    test('reconstrói uma viagem a partir dos dados do banco', () {
      final viagem = Viagem.fromMap({
        'id': 10,
        'usuario_id': 2,
        'destino_id': 5,
        'destino_nome': 'Ouro Preto',
        'destino_uf': 'MG',
        'data_ida': '2026-03-05',
        'data_volta': '2026-03-09',
        'pessoas': 3,
        'orcamento': 4500,
        'custo_estimado': 4000,
        'match_percent': 92,
        'status': 'Confirmada',
        'observacoes': 'Levar documentos',
      });

      expect(viagem.id, 10);
      expect(viagem.destinoNome, 'Ouro Preto');
      expect(viagem.destinoUf, 'MG');
      expect(viagem.dias, 5);
      expect(viagem.status, 'Confirmada');
      expect(viagem.observacoes, 'Levar documentos');
    });

    test('copyWith altera somente os campos informados', () {
      final original = Viagem(
        id: 10,
        usuarioId: 2,
        destinoId: 5,
        dataIda: DateTime(2026, 3, 5),
        dataVolta: DateTime(2026, 3, 9),
        pessoas: 2,
        orcamento: 3000,
        custoEstimado: 2500,
        matchPercent: 90,
      );

      final atualizada = original.copyWith(
        pessoas: 4,
        status: 'Confirmada',
        observacoes: 'Viagem em família',
      );

      expect(atualizada.id, original.id);
      expect(atualizada.usuarioId, original.usuarioId);
      expect(atualizada.destinoId, original.destinoId);
      expect(atualizada.pessoas, 4);
      expect(atualizada.orcamento, 3000);
      expect(atualizada.status, 'Confirmada');
      expect(atualizada.observacoes, 'Viagem em família');
    });
  });

  group('Modelo de item do roteiro', () {
    test('converte item não concluído para mapa', () {
      const item = RoteiroItem(
        viagemId: 10,
        dia: 1,
        titulo: 'Visitar o centro histórico',
        descricao: 'Conhecer os pontos turísticos',
      );

      final mapa = item.toMap();

      expect(mapa['viagem_id'], 10);
      expect(mapa['dia'], 1);
      expect(mapa['titulo'], 'Visitar o centro histórico');
      expect(mapa['descricao'], 'Conhecer os pontos turísticos');
      expect(mapa['concluido'], 0);
    });

    test('reconstrói item concluído a partir do mapa', () {
      final item = RoteiroItem.fromMap({
        'id': 7,
        'viagem_id': 10,
        'dia': 2,
        'titulo': 'Visitar museu',
        'descricao': 'Passeio cultural',
        'concluido': 1,
      });

      expect(item.id, 7);
      expect(item.viagemId, 10);
      expect(item.dia, 2);
      expect(item.titulo, 'Visitar museu');
      expect(item.descricao, 'Passeio cultural');
      expect(item.concluido, isTrue);
    });

    test('interpreta zero como item não concluído', () {
      final item = RoteiroItem.fromMap({
        'id': 8,
        'viagem_id': 10,
        'dia': 3,
        'titulo': 'Passeio livre',
        'descricao': '',
        'concluido': 0,
      });

      expect(item.concluido, isFalse);
    });
  });

  group('Formatação de datas', () {
    test('formata data para o padrão ISO do banco', () {
      expect(dataIso(DateTime(2026, 3, 5)), '2026-03-05');
    });

    test('formata data para o padrão brasileiro', () {
      expect(dataBr(DateTime(2026, 3, 5)), '05/03/2026');
    });

    test('formata data curta com abreviação do mês', () {
      expect(dataCurta(DateTime(2026, 11, 12)), '12 nov');
    });
  });
}
