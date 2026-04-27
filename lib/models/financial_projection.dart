import 'package:intl/intl.dart';

class FinancialProjection {
  const FinancialProjection({
    required this.saldoAtual,
    required this.totalGastos,
    required this.percentualUsado,
    required this.mediaDiaria,
    required this.saldoFinal,
    required this.limiteDiario,
    required this.diaDinheiroAcaba,
    required this.diasRestantes,
    required this.alertas,
    required this.gastosPorCategoria,
  });

  final double saldoAtual;
  final double totalGastos;
  final double percentualUsado;
  final double mediaDiaria;
  final double saldoFinal;
  final double limiteDiario;
  final DateTime? diaDinheiroAcaba;
  final int diasRestantes;
  final List<String> alertas;
  final Map<String, double> gastosPorCategoria;

  bool get isCritical => saldoFinal < 0;

  double get perdaAnual => saldoFinal < 0 ? saldoFinal.abs() * 12 : 0;

  String get formattedDailyLimit => _currency(limiteDiario);
  String get formattedCurrentBalance => _currency(saldoAtual);
  String get formattedTotalSpent => _currency(totalGastos);
  String get formattedFinalBalance => _currency(saldoFinal);
  String get formattedAnnualLoss => _currency(perdaAnual);

  String get formattedRunOutDay {
    if (diaDinheiroAcaba == null) {
      return 'nao previsto';
    }
    return DateFormat('dd/MM').format(diaDinheiroAcaba!);
  }

  static String _currency(double value) {
    return NumberFormat.currency(locale: 'pt_BR', symbol: r'R$').format(value);
  }
}
