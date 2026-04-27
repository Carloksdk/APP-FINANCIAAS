import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../models/financial_projection.dart';
import '../models/transaction_model.dart';
import '../services/ai_assistant_service.dart';
import '../services/auth_service.dart';
import '../services/finance_service.dart';
import '../services/firestore_service.dart';
import '../widgets/app_button.dart';
import '../widgets/money_card.dart';
import 'forecast_screen.dart';
import 'goals_screen.dart';
import 'transactions_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.firebaseUser,
    required this.firestoreService,
    required this.financeService,
  });

  final User firebaseUser;
  final FirestoreService firestoreService;
  final FinanceService financeService;

  @override
  Widget build(BuildContext context) {
    const assistantService = AiAssistantService();
    final authService = AuthService();

    return StreamBuilder<AppUser?>(
      stream: firestoreService.watchUser(firebaseUser.uid),
      builder: (context, userSnapshot) {
        if (userSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final appUser = userSnapshot.data;
        if (appUser == null) {
          return const Scaffold(
            body: Center(child: Text('Complete o onboarding para continuar.')),
          );
        }

        return StreamBuilder<List<TransactionModel>>(
          stream: firestoreService.watchTransactions(firebaseUser.uid),
          builder: (context, transactionSnapshot) {
            final transactions = transactionSnapshot.data ?? [];
            final projection = financeService.buildProjection(
              user: appUser,
              transactions: transactions,
            );

            return Scaffold(
              appBar: AppBar(
                title: const Text('GranaIA'),
                actions: [
                  IconButton(
                    tooltip: 'Sair',
                    onPressed: authService.signOut,
                    icon: const Icon(Icons.logout),
                  ),
                ],
              ),
              body: RefreshIndicator(
                onRefresh: () async {},
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    _HeroCard(projection: projection),
                    const SizedBox(height: 18),
                    _Summary(projection: projection),
                    const SizedBox(height: 18),
                    _Alerts(alerts: projection.alertas),
                    const SizedBox(height: 18),
                    _AssistantCard(
                      answer: assistantService.answer(
                        'Posso gastar hoje?',
                        projection,
                      ),
                    ),
                    const SizedBox(height: 18),
                    _Actions(
                      appUser: appUser,
                      projection: projection,
                      transactions: transactions,
                      firestoreService: firestoreService,
                      financeService: financeService,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.projection});

  final FinancialProjection projection;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: projection.isCritical ? Colors.red.shade600 : Colors.green.shade600,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            blurRadius: 22,
            color: Colors.black12,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Hoje voce pode gastar',
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            projection.formattedDailyLimit,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Voce pode ficar sem dinheiro: ${projection.formattedRunOutDay}',
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.projection});

  final FinancialProjection projection;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Resumo', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.45,
          children: [
            MoneyCard(
              title: 'Saldo atual',
              value: projection.formattedCurrentBalance,
              icon: Icons.account_balance_wallet_outlined,
            ),
            MoneyCard(
              title: 'Gasto no mes',
              value: projection.formattedTotalSpent,
              icon: Icons.trending_down,
              color: Colors.red.shade500,
            ),
            MoneyCard(
              title: 'Orcamento usado',
              value: '${(projection.percentualUsado * 100).clamp(0, 999).toStringAsFixed(0)}%',
              icon: Icons.pie_chart_outline,
            ),
            MoneyCard(
              title: 'Dias restantes',
              value: '${projection.diasRestantes}',
              icon: Icons.calendar_today_outlined,
            ),
          ],
        ),
      ],
    );
  }
}

class _Alerts extends StatelessWidget {
  const _Alerts({required this.alerts});

  final List<String> alerts;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Alertas inteligentes', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        ...alerts.map(
          (alert) => Card(
            child: ListTile(
              leading: Icon(
                alert.startsWith('Alerta critico') ? Icons.warning_amber : Icons.tips_and_updates,
                color: alert.startsWith('Alerta critico') ? Colors.red : Colors.green,
              ),
              title: Text(alert),
            ),
          ),
        ),
      ],
    );
  }
}

class _AssistantCard extends StatelessWidget {
  const _AssistantCard({required this.answer});

  final String answer;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.green.shade50,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.smart_toy_outlined, color: Colors.green.shade700),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Assistente IA',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text(answer),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({
    required this.appUser,
    required this.projection,
    required this.transactions,
    required this.firestoreService,
    required this.financeService,
  });

  final AppUser appUser;
  final FinancialProjection projection;
  final List<TransactionModel> transactions;
  final FirestoreService firestoreService;
  final FinanceService financeService;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppButton(
          label: 'Adicionar gasto',
          icon: Icons.add,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => TransactionsScreen(
                userId: appUser.id,
                transactions: transactions,
                firestoreService: firestoreService,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ForecastScreen(
                      user: appUser,
                      projection: projection,
                    ),
                  ),
                ),
                icon: const Icon(Icons.show_chart),
                label: const Text('Ver previsao'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => GoalsScreen(
                      user: appUser,
                      firestoreService: firestoreService,
                      financeService: financeService,
                    ),
                  ),
                ),
                icon: const Icon(Icons.flag_outlined),
                label: const Text('Metas'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
