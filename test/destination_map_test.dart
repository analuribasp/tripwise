
import 'package:flutter_test/flutter_test.dart';

import 'package:tripwise/models/destination.dart';

void main() {
  group('Conversão de dados de destinos', () {
    test('converte os dados básicos de um destino', () {
      final destino = Destination.fromMap({
        'id': 1,
        'nome': 'Ouro Preto',
        'uf': 'MG',
        'categorias': 'Cultura,História',
        'info_transporte': 'Carro',
        'descricao': 'Cidade histórica mineira',
        'destaque': 'Arquitetura colonial',
        'match_base': 85,
      });

      expect(destino.id, 1);
      expect(destino.name, 'Ouro Preto');
      expect(destino.state, 'MG');
      expect(destino.categorias, ['Cultura', 'História']);
      expect(destino.travelInfo, 'Carro');
      expect(destino.description, 'Cidade histórica mineira');
      expect(destino.highlight, 'Arquitetura colonial');
      expect(destino.matchBase, 85);
    });

    test('utiliza valores padrão quando campos opcionais estão vazios', () {
      final destino = Destination.fromMap({
        'id': 2,
        'nome': 'Destino Teste',
        'uf': 'BA',
        'categorias': 'Praia',
        'match_base': 70,
      });

      expect(destino.travelInfo, '');
      expect(destino.description, '');
      expect(destino.highlight, '');
      expect(destino.costs, isEmpty);
      expect(destino.itinerary, isEmpty);
    });

    test('associa custos e roteiro recebidos na conversão', () {
      final destino = Destination.fromMap(
        {
          'id': 3,
          'nome': 'Serra Teste',
          'uf': 'MG',
          'categorias': 'Natureza',
          'info_transporte': 'Carro',
          'descricao': '',
          'destaque': '',
          'match_base': 90,
        },
        costs: const [
          CostItem('Transporte', 150, 'pessoa'),
          CostItem('Hospedagem', 200, 'noite'),
        ],
        itinerary: const [
          DayPlan(1, 'Trilha', 'Conhecer a região'),
          DayPlan(2, 'Cachoeira', 'Visitar a cachoeira'),
        ],
      );

      expect(destino.costs.length, 2);
      expect(destino.costs.first.label, 'Transporte');
      expect(destino.itinerary.length, 2);
      expect(destino.itinerary.first.titulo, 'Trilha');
      expect(destino.itinerary.last.dia, 2);
    });

    test('converte um custo recebido do banco', () {
      final custo = CostItem.fromMap({
        'item': 'Alimentação',
        'valor': 85,
        'unidade': 'pessoa_dia',
      });

      expect(custo.label, 'Alimentação');
      expect(custo.valor, 85.0);
      expect(custo.unidade, 'pessoa_dia');
      expect(custo.totalPara(dias: 2, pessoas: 3), 510);
    });

    test('converte um dia do roteiro recebido do banco', () {
      final dia = DayPlan.fromMap({
        'dia': 3,
        'titulo': 'Visitar museu',
        'descricao': 'Conhecer o acervo histórico',
      });

      expect(dia.dia, 3);
      expect(dia.titulo, 'Visitar museu');
      expect(dia.descricao, 'Conhecer o acervo histórico');
    });

    test('utiliza descrição vazia quando o roteiro não possui descrição', () {
      final dia = DayPlan.fromMap({
        'dia': 1,
        'titulo': 'Passeio livre',
      });

      expect(dia.dia, 1);
      expect(dia.titulo, 'Passeio livre');
      expect(dia.descricao, '');
    });
  });
}
