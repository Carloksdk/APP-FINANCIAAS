import 'package:flutter/material.dart';

import '../models/transaction_model.dart';
import '../services/firestore_service.dart';
import '../widgets/transaction_tile.dart';
import 'transaction_form_screen.dart';

class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({
    super.key,
    required this.userId,
    required this.transactions,
    required this.firestoreService,
  });

  final String userId;
  final List<TransactionModel> transactions;
  final FirestoreService firestoreService;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gastos')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Adicionar gasto'),
      ),
      body: transactions.isEmpty
          ? const Center(
              child: Text('Nenhum gasto ainda. Adicione o primeiro em 1 clique.'),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: transactions.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final transaction = transactions[index];
                return TransactionTile(
                  transaction: transaction,
                  onEdit: () => _openForm(context, transaction),
                  onDelete: () => firestoreService.deleteTransaction(transaction.id),
                );
              },
            ),
    );
  }

  Future<void> _openForm(
    BuildContext context, [
    TransactionModel? transaction,
  ]) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TransactionFormScreen(
          userId: userId,
          firestoreService: firestoreService,
          transaction: transaction,
        ),
      ),
    );
  }
}
