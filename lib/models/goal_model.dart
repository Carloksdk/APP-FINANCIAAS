class GoalModel {
  const GoalModel({
    required this.userId,
    required this.valorEconomizar,
  });

  final String userId;
  final double valorEconomizar;

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'valor_meta': valorEconomizar,
    };
  }
}
