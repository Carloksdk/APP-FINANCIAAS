import 'package:flutter_test/flutter_test.dart';
import 'package:granaia/models/app_user.dart';
import 'package:granaia/models/transaction_model.dart';
import 'package:granaia/services/finance_service.dart';

void main() {
  group('FinanceService', () {
    test('calcula saldo, limite diario e previsao do ciclo', () {
      final service = FinanceService();
      final user = const AppUser(
        id: 'user-1',
        renda: 3000,
        objetivo: 'controlar gastos',
        diaPagamento: 1,
      );
      final transactions = [
        TransactionModel(
          id: 't1',
          userId: user.id,
          valor: 300,
          categoria: 'alimentação',
          data: DateTime(2026, 4, 2),
          descricao: 'mercado',
        ),
        TransactionModel(
          id: 't2',
          userId: user.id,
          valor: 200,
          categoria: 'transporte',
          data: DateTime(2026, 4, 5),
          descricao: 'uber',
        ),
      ];

      final projection = service.buildProjection(
        user: user,
        transactions: transactions,
        now: DateTime(2026, 4, 10),
      );

      expect(projection.totalGastos, 500);
      expect(projection.saldoAtual, 2500);
      expect(projection.mediaDiaria, 50);
      expect(projection.diasRestantes, 21);
      expect(projection.saldoFinal, 1450);
      expect(projection.limiteDiario, closeTo(119.04, 0.01));
    });

    test('gera alerta critico quando saldo final fica negativo', () {
      final service = FinanceService();
      final user = const AppUser(
        id: 'user-1',
        renda: 1000,
        objetivo: 'economizar',
        diaPagamento: 1,
      );

      final projection = service.buildProjection(
        user: user,
        transactions: [
          TransactionModel(
            id: 't1',
            userId: user.id,
            valor: 900,
            categoria: 'lazer',
            data: DateTime(2026, 4, 2),
            descricao: 'evento',
          ),
        ],
        now: DateTime(2026, 4, 3),
      );

      expect(projection.isCritical, isTrue);
      expect(projection.alertas.first, startsWith('Alerta critico'));
    });
  });
}
