import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/app_user.dart';
import '../models/goal_model.dart';
import '../services/finance_service.dart';
import '../services/firestore_service.dart';
import '../widgets/app_button.dart';
import '../widgets/money_card.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({
    super.key,
    required this.user,
    required this.firestoreService,
    required this.financeService,
  });

  final AppUser user;
  final FirestoreService firestoreService;
  final FinanceService financeService;

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  final _controller = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _controller.text = widget.user.metaEconomia == 0
        ? ''
        : widget.user.metaEconomia.toStringAsFixed(2);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final value = double.tryParse(_controller.text.replaceAll(',', '.')) ?? 0;
    if (value <= 0) return;
    setState(() => _isLoading = true);
    try {
      await widget.firestoreService.saveGoal(
        GoalModel(userId: widget.user.id, valorEconomizar: value),
      );
      if (!mounted) return;
      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao salvar meta: $error')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dailyGoal = widget.financeService.dailyGoal(widget.user, DateTime.now());
    final currency = NumberFormat.currency(locale: 'pt_BR', symbol: r'R$');

    return Scaffold(
      appBar: AppBar(title: const Text('Metas')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          MoneyCard(
            title: 'Para cumprir sua meta',
            subtitle: 'Reserve por dia',
            value: currency.format(dailyGoal),
            color: Colors.green.shade700,
            icon: Icons.flag_outlined,
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Valor a economizar no ciclo',
              prefixText: r'R$ ',
            ),
          ),
          const SizedBox(height: 20),
          AppButton(
            label: 'Salvar meta',
            isLoading: _isLoading,
            onPressed: _save,
          ),
          const SizedBox(height: 12),
          Text(
            'O GranaIA recalcula automaticamente quanto voce pode gastar por dia considerando sua meta.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey.shade700,
                ),
          ),
        ],
      ),
    );
  }
}
