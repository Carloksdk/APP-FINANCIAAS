import '../models/app_user.dart';
import '../models/financial_projection.dart';
import '../models/transaction_model.dart';

class FinanceService {
  FinancialProjection buildProjection({
    required AppUser user,
    required List<TransactionModel> transactions,
    DateTime? now,
  }) {
    final referenceDate = now ?? DateTime.now();
    final monthTransactions = transactions
        .where((transaction) => _isInCurrentCycle(transaction.data, user, referenceDate))
        .toList();
    final totalGastos = monthTransactions.fold<double>(
      0,
      (total, transaction) => total + transaction.valor,
    );
    final saldoAtual = user.renda - totalGastos;
    final diasPassados = _daysPassedInCycle(user, referenceDate);
    final diasRestantes = _daysRemainingInCycle(user, referenceDate);
    final mediaDiaria = diasPassados == 0 ? totalGastos : totalGastos / diasPassados;
    final projecao = mediaDiaria * diasRestantes;
    final saldoFinal = saldoAtual - projecao;
    final limiteDiario = diasRestantes <= 0 ? saldoAtual : saldoAtual / diasRestantes;
    final diaAcaba = _estimateDepletionDay(
      currentBalance: saldoAtual,
      dailyAverage: mediaDiaria,
      now: referenceDate,
      cycleEnd: _cycleEnd(user, referenceDate),
    );
    final categorias = _totalsByCategory(monthTransactions);
    final alerts = buildAlerts(
      user: user,
      saldoFinal: saldoFinal,
      categorias: categorias,
      transactions: monthTransactions,
    );

    return FinancialProjection(
      saldoAtual: saldoAtual,
      totalGastos: totalGastos,
      percentualUsado: user.renda <= 0 ? 0 : totalGastos / user.renda,
      mediaDiaria: mediaDiaria,
      saldoFinal: saldoFinal,
      limiteDiario: limiteDiario,
      diaDinheiroAcaba: diaAcaba,
      diasRestantes: diasRestantes,
      alertas: alerts,
      gastosPorCategoria: categorias,
    );
  }

  double dailyGoal(AppUser user, DateTime now) {
    final remaining = _daysRemainingInCycle(user, now);
    if (user.metaEconomia <= 0 || remaining <= 0) {
      return 0;
    }
    return user.metaEconomia / remaining;
  }

  String answerAssistant(String question, FinancialProjection projection) {
    final normalized = question.toLowerCase().trim();
    if (normalized.contains('posso') && normalized.contains('gastar')) {
      if (projection.limiteDiario <= 0) {
        return 'Hoje e melhor nao gastar: seu saldo esta em risco.';
      }
      return 'Sim, mas tente ficar ate ${projection.formattedDailyLimit} hoje.';
    }
    if (projection.saldoFinal < 0) {
      return 'Seu ritmo atual indica saldo negativo. Reduza gastos variaveis agora.';
    }
    return 'Voce esta no controle. Mantenha o gasto diario dentro do limite recomendado.';
  }

  List<String> buildAlerts({
    required AppUser user,
    required double saldoFinal,
    required Map<String, double> categorias,
    required List<TransactionModel> transactions,
  }) {
    final alerts = <String>[];
    if (saldoFinal < 0) {
      alerts.add('Alerta critico: risco de saldo negativo ate o fim do mes.');
    }
    for (final entry in categorias.entries) {
      if (user.renda > 0 && entry.value > user.renda * 0.3) {
        alerts.add('Gasto excessivo em ${entry.key}: passou de 30% da renda.');
      }
    }
    final recurring = _detectRecurring(transactions);
    if (recurring.isNotEmpty) {
      alerts.add('Assinaturas detectadas: revise ${recurring.join(', ')}.');
    }
    if (alerts.isEmpty) {
      alerts.add('Tudo certo: voce esta dentro do plano financeiro.');
    }
    return alerts;
  }

  Map<String, double> _totalsByCategory(List<TransactionModel> transactions) {
    final totals = <String, double>{};
    for (final transaction in transactions) {
      totals.update(
        transaction.categoria,
        (value) => value + transaction.valor,
        ifAbsent: () => transaction.valor,
      );
    }
    return totals;
  }

  List<String> _detectRecurring(List<TransactionModel> transactions) {
    final byDescription = <String, int>{};
    for (final transaction in transactions) {
      final description = transaction.descricao.toLowerCase().trim();
      if (description.isEmpty) {
        continue;
      }
      byDescription.update(description, (count) => count + 1, ifAbsent: () => 1);
    }
    return byDescription.entries
        .where((entry) => entry.value >= 2)
        .map((entry) => entry.key)
        .toList();
  }

  DateTime? _estimateDepletionDay({
    required double currentBalance,
    required double dailyAverage,
    required DateTime now,
    required DateTime cycleEnd,
  }) {
    if (currentBalance > 0 && dailyAverage <= 0) {
      return null;
    }
    if (currentBalance <= 0) {
      return now;
    }
    final daysUntilEmpty = (currentBalance / dailyAverage).ceil();
    final date = DateTime(now.year, now.month, now.day).add(Duration(days: daysUntilEmpty));
    return date.isAfter(cycleEnd) ? null : date;
  }

  bool _isInCurrentCycle(DateTime date, AppUser user, DateTime now) {
    final start = _cycleStart(user, now);
    final end = _cycleEnd(user, now);
    return !date.isBefore(start) && date.isBefore(end.add(const Duration(days: 1)));
  }

  int _daysPassedInCycle(AppUser user, DateTime now) {
    final start = _cycleStart(user, now);
    return now.difference(start).inDays + 1;
  }

  int _daysRemainingInCycle(AppUser user, DateTime now) {
    final end = _cycleEnd(user, now);
    return end.difference(DateTime(now.year, now.month, now.day)).inDays + 1;
  }

  DateTime _cycleStart(AppUser user, DateTime now) {
    final day = user.diaPagamento.clamp(1, 28);
    final candidate = DateTime(now.year, now.month, day);
    if (now.isBefore(candidate)) {
      return DateTime(now.year, now.month - 1, day);
    }
    return candidate;
  }

  DateTime _cycleEnd(AppUser user, DateTime now) {
    final start = _cycleStart(user, now);
    return DateTime(start.year, start.month + 1, start.day).subtract(const Duration(days: 1));
  }
}
