
import 'package:flutter_test/flutter_test.dart';
import 'package:tripwise/models/trip_preferences.dart';

void main() {
  group('Preferências do Travel Match', () {
    test('inicia com os valores padrão do questionário', () {
      final preferencias = TripPreferences.initial();

      expect(preferencias.origem, 'Belo Horizonte');
      expect(preferencias.orcamento, 2500);
      expect(preferencias.dias, 5);
      expect(preferencias.pessoas, 2);
      expect(preferencias.tipo, 'Praia');
      expect(preferencias.prioridade, 'Economia');
    });

    test('copyWith atualiza somente os campos informados', () {
      final original = TripPreferences.initial();

      final atualizada = original.copyWith(
        origem: 'São Paulo',
        orcamento: 4000,
        pessoas: 3,
      );

      expect(atualizada.origem, 'São Paulo');
      expect(atualizada.orcamento, 4000);
      expect(atualizada.pessoas, 3);

      expect(atualizada.dias, original.dias);
      expect(atualizada.tipo, original.tipo);
      expect(atualizada.prioridade, original.prioridade);
    });

    test('resumo apresenta corretamente as preferências', () {
      final preferencias = TripPreferences.initial();

      expect(preferencias.resumo, [
        'Belo Horizonte',
        'R\$ 2.500',
        '5 dias',
        '2 pessoas',
        'Praia',
        'Economia',
      ]);
    });

    test('resumo utiliza singular quando há apenas uma pessoa', () {
      final preferencias = TripPreferences.initial().copyWith(
        pessoas: 1,
      );

      expect(preferencias.resumo[3], '1 pessoa');
    });
  });

  group('Formatação de valores em reais', () {
    test('formata valores com separador de milhar', () {
      expect(formatBRL(2500), 'R\$ 2.500');
      expect(formatBRL(15000), 'R\$ 15.000');
      expect(formatBRL(1234567), 'R\$ 1.234.567');
    });

    test('formata corretamente o valor zero', () {
      expect(formatBRL(0), 'R\$ 0');
    });

    test('formata valores negativos', () {
      expect(formatBRL(-1500), '-R\$ 1.500');
    });

    test('arredonda valores com casas decimais', () {
      expect(formatBRL(2500.4), 'R\$ 2.500');
      expect(formatBRL(2500.6), 'R\$ 2.501');
    });
  });
}
