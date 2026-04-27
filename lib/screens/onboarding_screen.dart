import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../services/firestore_service.dart';
import '../widgets/app_button.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.userId,
    required this.firestoreService,
  });

  final String userId;
  final FirestoreService firestoreService;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _rendaController = TextEditingController();
  final _diaController = TextEditingController(text: '5');
  var _objetivo = 'controlar gastos';
  var _loading = false;
  String? _error;

  @override
  void dispose() {
    _rendaController.dispose();
    _diaController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await widget.firestoreService.saveUser(
        AppUser(
          id: widget.userId,
          renda: double.parse(_rendaController.text.replaceAll(',', '.')),
          objetivo: _objetivo,
          diaPagamento: int.parse(_diaController.text),
        ),
      );
    } catch (error) {
      setState(() => _error = 'Nao foi possivel salvar seu perfil.');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 32),
                Text(
                  'Vamos montar seu plano',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'A GranaIA usa esses dados para prever seu saldo e limite diario.',
                  style: TextStyle(color: Colors.grey.shade700),
                ),
                const SizedBox(height: 28),
                Text(
                  'Seu objetivo',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _choice('economizar'),
                    _choice('sair das dividas'),
                    _choice('controlar gastos'),
                  ],
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _rendaController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Renda mensal',
                    prefixText: r'R$ ',
                  ),
                  validator: (value) {
                    final parsed =
                        double.tryParse((value ?? '').replaceAll(',', '.'));
                    if (parsed == null || parsed <= 0) {
                      return 'Informe sua renda mensal.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _diaController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Dia de recebimento',
                  ),
                  validator: (value) {
                    final parsed = int.tryParse(value ?? '');
                    if (parsed == null || parsed < 1 || parsed > 28) {
                      return 'Use um dia entre 1 e 28.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                if (_error != null)
                  Text(_error!, style: const TextStyle(color: Colors.red)),
                const SizedBox(height: 16),
                AppButton(
                  label: 'Comecar',
                  isLoading: _loading,
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _choice(String label) {
    final selected = _objetivo == label;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _objetivo = label),
      selectedColor: Colors.green.shade100,
      labelStyle: TextStyle(
        color: selected ? Colors.green.shade900 : Colors.black87,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
    );
  }
}
