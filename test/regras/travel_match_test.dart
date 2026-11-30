
import 'package:flutter_test/flutter_test.dart';

import 'package:tripwise/data/destino_repository.dart';
import 'package:tripwise/models/destination.dart';
import 'package:tripwise/models/trip_preferences.dart';

void main() {
  const destinoPraia = Destination(
    id: 1,
    name: 'Praia Teste',
    state: 'BA',
    categorias: ['Praia'],
    travelInfo: 'Avião',
    description: 'Destino de teste',
    highlight: 'Praias bonitas',
    matchBase: 80,
    costs: [
      CostItem('Transporte', 100, 'pessoa'),
    ],
  );

  group('Regras de compatibilidade do Travel Match', () {
    test('mantém a pontuação quando o tipo de viagem combina', () {
      const preferencias = TripPreferences(
        origem: 'Belo Horizonte',
        orcamento: 1000,
        dias: 5,
        pessoas: 2,
        tipo: 'Praia',
        prioridade: 'Conforto',
      );

      final resultado = DestinoRepository.avaliar(
        destinoPraia,
        preferencias,
      );

      expect(resultado.percent, 80);
      expect(
        resultado.motivos,
        contains('Combina com viagem de praia'),
      );
      expect(
        resultado.motivos,
        contains('Cabe no orçamento para 2 pessoas'),
      );
      expect(
        resultado.motivos,
        contains('Praias bonitas'),
      );
    });

    test('reduz a pontuação quando o tipo não combina', () {
      const preferencias = TripPreferences(
        origem: 'Belo Horizonte',
        orcamento: 1000,
        dias: 5,
        pessoas: 2,
        tipo: 'Montanha',
        prioridade: 'Conforto',
      );

      final resultado = DestinoRepository.avaliar(
        destinoPraia,
        preferencias,
      );

      expect(resultado.percent, 50);
      expect(
        resultado.motivos,
        isNot(contains('Combina com viagem de montanha')),
      );
    });

    test('adiciona bônus para a prioridade Economia', () {
      const preferencias = TripPreferences(
        origem: 'Belo Horizonte',
        orcamento: 1000,
        dias: 5,
        pessoas: 2,
        tipo: 'Praia',
        prioridade: 'Economia',
      );

      final resultado = DestinoRepository.avaliar(
        destinoPraia,
        preferencias,
      );

      expect(resultado.percent, 83);
    });

    test('adiciona bônus para Experiência em destinos de natureza', () {
      const destinoNatureza = Destination(
        id: 2,
        name: 'Serra Teste',
        state: 'MG',
        categorias: ['Natureza'],
        travelInfo: 'Carro',
        description: '',
        highlight: '',
        matchBase: 80,
      );

      const preferencias = TripPreferences(
        origem: 'Belo Horizonte',
        orcamento: 1000,
        dias: 5,
        pessoas: 2,
        tipo: 'Natureza',
        prioridade: 'Experiência',
      );

      final resultado = DestinoRepository.avaliar(
        destinoNatureza,
        preferencias,
      );

      expect(resultado.percent, 83);
    });

    test('aplica penalidade quando o destino ultrapassa o orçamento', () {
      const preferencias = TripPreferences(
        origem: 'Belo Horizonte',
        orcamento: 100,
        dias: 5,
        pessoas: 2,
        tipo: 'Praia',
        prioridade: 'Conforto',
      );

      final resultado = DestinoRepository.avaliar(
        destinoPraia,
        preferencias,
      );

      expect(resultado.custo, 200);
      expect(resultado.percent, 50);
      expect(
        resultado.motivos,
        contains('Passa R\$ 100 do orçamento'),
      );
    });

    test('limita a pontuação máxima a 99', () {
      const destino = Destination(
        id: 3,
        name: 'Destino Excelente',
        state: 'MG',
        categorias: ['Natureza'],
        travelInfo: 'Carro',
        description: '',
        highlight: '',
        matchBase: 98,
      );

      const preferencias = TripPreferences(
        origem: 'Belo Horizonte',
        orcamento: 1000,
        dias: 5,
        pessoas: 2,
        tipo: 'Natureza',
        prioridade: 'Experiência',
      );

      final resultado = DestinoRepository.avaliar(
        destino,
        preferencias,
      );

      expect(resultado.percent, 99);
    });

    test('limita a pontuação mínima a 30', () {
      const destino = Destination(
        id: 4,
        name: 'Destino Distante',
        state: 'AM',
        categorias: ['Praia'],
        travelInfo: 'Avião',
        description: '',
        highlight: '',
        matchBase: 30,
        costs: [
          CostItem('Transporte', 10000, 'pessoa'),
        ],
      );

      const preferencias = TripPreferences(
        origem: 'Belo Horizonte',
        orcamento: 100,
        dias: 5,
        pessoas: 2,
        tipo: 'Montanha',
        prioridade: 'Conforto',
      );

      final resultado = DestinoRepository.avaliar(
        destino,
        preferencias,
      );

      expect(resultado.percent, 30);
    });
  });
}
