import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/transaction_model.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.transaction,
    required this.onEdit,
    required this.onDelete,
  });

  final TransactionModel transaction;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(locale: 'pt_BR', symbol: r'R$');
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.green.shade50,
          child: Icon(_iconFor(transaction.categoria), color: Colors.green),
        ),
        title: Text(transaction.descricao.isEmpty ? transaction.categoria : transaction.descricao),
        subtitle: Text(
          '${transaction.categoria} • ${DateFormat('dd/MM/yyyy').format(transaction.data)}',
        ),
        trailing: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          children: [
            Text(
              currency.format(transaction.valor),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            IconButton(
              tooltip: 'Editar',
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Excluir',
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline, color: Colors.red),
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconFor(String category) {
    switch (category) {
      case 'alimentação':
        return Icons.restaurant;
      case 'transporte':
        return Icons.directions_bus;
      case 'lazer':
        return Icons.sports_esports;
      case 'contas':
        return Icons.receipt_long;
      default:
        return Icons.payments_outlined;
    }
  }
}
