import 'database_helper.dart';

/// Plano do usuário (grátis ou premium) e a regra de limite do plano grátis.
class PlanoRepository {
  PlanoRepository._();

  static const gratis = 'gratis';
  static const premium = 'premium';

  /// Quantas viagens o plano grátis pode ter salvas ao mesmo tempo.
  static const limiteViagensGratis = 3;

  /// READ: plano do usuário ('gratis' quando não encontra).
  static Future<String> planoDe(int usuarioId) async {
    final db = await DatabaseHelper.db();
    final linhas = await db.query('usuarios',
        columns: ['plano'], where: 'id = ?', whereArgs: [usuarioId], limit: 1);
    if (linhas.isEmpty) return gratis;
    return (linhas.first['plano'] as String?) ?? gratis;
  }

  static Future<bool> isPremium(int usuarioId) async =>
      await planoDe(usuarioId) == premium;

  /// UPDATE: troca o plano. A assinatura do app é uma simulação.
  static Future<void> definir(int usuarioId, String plano) async {
    if (plano != gratis && plano != premium) {
      throw ArgumentError('Plano inválido: $plano');
    }
    final db = await DatabaseHelper.db();
    await db.update('usuarios', {'plano': plano},
        where: 'id = ?', whereArgs: [usuarioId]);
  }

  static Future<int> contarViagens(int usuarioId) async {
    final db = await DatabaseHelper.db();
    final linhas = await db.rawQuery(
        'SELECT COUNT(*) AS n FROM viagens WHERE usuario_id = ?', [usuarioId]);
    return linhas.first['n'] as int;
  }

  /// O plano grátis guarda até [limiteViagensGratis] viagens; o Premium, sem limite.
  static Future<bool> podeSalvarViagem(int usuarioId) async {
    if (await isPremium(usuarioId)) return true;
    return await contarViagens(usuarioId) < limiteViagensGratis;
  }
}
