import '../models/financial_projection.dart';

class AiAssistantService {
  const AiAssistantService();

  String answer(String question, FinancialProjection projection) {
    final normalized = question.toLowerCase().trim();

    if (normalized.contains('posso gastar') ||
        normalized.contains('gastar hoje')) {
      if (projection.limiteDiario <= 0) {
        return 'Hoje o ideal e nao gastar. Seu saldo esta em risco.';
      }
      return 'Voce pode gastar ate ${projection.formattedDailyLimit} hoje sem fugir da previsao.';
    }

    if (normalized.contains('dinheiro acaba') ||
        normalized.contains('sem dinheiro')) {
      if (projection.diaDinheiroAcaba == null) {
        return 'Mantendo esse ritmo, seu dinheiro chega ate o fim do mes.';
      }
      return 'Nesse ritmo, o dinheiro pode acabar em ${projection.formattedRunOutDay}.';
    }

    if (normalized.contains('economizar')) {
      return 'Para economizar, tente ficar abaixo de ${projection.formattedDailyLimit} por dia.';
    }

    return 'Pergunte algo como: "Posso gastar hoje?" para receber uma decisao rapida.';
  }
}
