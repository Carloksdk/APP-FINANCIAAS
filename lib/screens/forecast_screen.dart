import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../models/financial_projection.dart';

class ForecastScreen extends StatelessWidget {
  const ForecastScreen({
    super.key,
    required this.user,
    required this.projection,
  });

  final AppUser user;
  final FinancialProjection projection;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Previsao')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Saldo previsto no fim do ciclo'),
                  const SizedBox(height: 8),
                  Text(
                    projection.formattedFinalBalance,
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          color: projection.isCritical
                              ? colorScheme.error
                              : colorScheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    projection.perdaAnual > 0
                        ? 'Se continuar assim, voce perdera ${projection.formattedAnnualLoss} por ano.'
                        : 'Se continuar assim, voce fecha o mes no positivo.',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Grafico simples',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          _ForecastBars(user: user, projection: projection),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Decisao automatica',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    projection.isCritical
                        ? 'Reduza gastos variaveis agora para evitar saldo negativo.'
                        : 'Mantenha seus gastos abaixo de ${projection.formattedDailyLimit} por dia.',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ForecastBars extends StatelessWidget {
  const _ForecastBars({
    required this.user,
    required this.projection,
  });

  final AppUser user;
  final FinancialProjection projection;

  @override
  Widget build(BuildContext context) {
    final maxValue = [
      user.renda,
      projection.totalGastos,
      projection.saldoFinal.abs(),
    ].reduce((a, b) => a > b ? a : b);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _Bar(
              label: 'Renda',
              value: user.renda,
              maxValue: maxValue,
              color: Colors.green,
            ),
            _Bar(
              label: 'Gasto',
              value: projection.totalGastos,
              maxValue: maxValue,
              color: Colors.redAccent,
            ),
            _Bar(
              label: 'Saldo final',
              value: projection.saldoFinal.abs(),
              maxValue: maxValue,
              color: projection.isCritical ? Colors.red : Colors.green,
            ),
          ],
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.label,
    required this.value,
    required this.maxValue,
    required this.color,
  });

  final String label;
  final double value;
  final double maxValue;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final widthFactor = maxValue <= 0 ? 0.0 : (value / maxValue).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: widthFactor,
              minHeight: 14,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}
