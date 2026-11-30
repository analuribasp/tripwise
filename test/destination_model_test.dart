
import 'package:flutter_test/flutter_test.dart';

import 'package:tripwise/models/destination.dart';

void main() {
  group('Modelo de custos dos destinos', () {
    test('calcula custos por pessoa', () {
      const custo = CostItem('Alimentação', 100, 'pessoa');

      final total = custo.totalPara(
        dias: 4,
        pessoas: 3,
      );

      expect(total, 300);
    });

    test('calcula hospedagem por noite e quantidade de quartos', () {
      const custo = CostItem('Hospedagem', 200, 'noite');

      final total = custo.totalPara(
        dias: 4,
        pessoas: 3,
      );

      // 3 noites e 2 quartos para 3 pessoas.
      expect(total, 1200);
    });

    test('calcula custos por pessoa e por dia', () {
      const custo = CostItem('Alimentação', 50, 'pessoa_dia');

      final total = custo.totalPara(
        dias: 4,
        pessoas: 3,
      );

      expect(total, 600);
    });

    test('considera pelo menos uma noite em viagens de um dia', () {
      const custo = CostItem('Hospedagem', 200, 'noite');

      final total = custo.totalPara(
        dias: 1,
        pessoas: 2,
      );

      expect(total, 200);
    });

    test('soma todos os custos para estimar o valor do destino', () {
      const destino = Destination(
        id: 1,
        name: 'Praia Azul',
        state: 'BA',
        categorias: ['Praia'],
        travelInfo: 'Avião',
        description: 'Destino de praia',
        highlight: 'Praias bonitas',
        matchBase: 90,
        costs: [
          CostItem('Transporte', 100, 'pessoa'),
          CostItem('Hospedagem', 200, 'noite'),
          CostItem('Alimentação', 50, 'pessoa_dia'),
        ],
      );

      final total = destino.custoPara(
        dias: 4,
        pessoas: 3,
      );

      // Transporte: 300
      // Hospedagem: 1200
      // Alimentação: 600
      expect(total, 2100);
    });

    test('apresenta as categorias em letras minúsculas', () {
      const destino = Destination(
        id: 1,
        name: 'Destino Teste',
        state: 'MG',
        categorias: ['Praia', 'Aventura'],
        travelInfo: 'Carro',
        description: '',
        highlight: '',
        matchBase: 80,
      );

      expect(destino.category, 'praia + aventura');
    });

    test('calcula a diferença entre orçamento e custo estimado', () {
      const destino = Destination(
        id: 1,
        name: 'Destino Teste',
        state: 'MG',
        categorias: ['Montanha'],
        travelInfo: 'Carro',
        description: '',
        highlight: '',
        matchBase: 85,
      );

      const resultado = MatchResult(
        destino: destino,
        percent: 85,
        custo: 1800,
        orcamento: 2500,
        dias: 5,
        pessoas: 2,
        motivos: ['Dentro do orçamento'],
      );

      expect(resultado.folga, 700);
    });
  });
}
