class AppUser {
  const AppUser({
    required this.id,
    required this.renda,
    required this.objetivo,
    required this.diaPagamento,
    this.metaEconomia = 0,
  });

  final String id;
  final double renda;
  final String objetivo;
  final int diaPagamento;
  final double metaEconomia;

  factory AppUser.fromMap(String id, Map<String, dynamic> map) {
    return AppUser(
      id: id,
      renda: (map['renda'] as num?)?.toDouble() ?? 0,
      objetivo: map['objetivo'] as String? ?? 'controlar gastos',
      diaPagamento: (map['dia_pagamento'] as num?)?.toInt() ?? 1,
      metaEconomia: (map['meta_economia'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'renda': renda,
      'objetivo': objetivo,
      'dia_pagamento': diaPagamento,
      'meta_economia': metaEconomia,
    };
  }

  AppUser copyWith({
    double? renda,
    String? objetivo,
    int? diaPagamento,
    double? metaEconomia,
  }) {
    return AppUser(
      id: id,
      renda: renda ?? this.renda,
      objetivo: objetivo ?? this.objetivo,
      diaPagamento: diaPagamento ?? this.diaPagamento,
      metaEconomia: metaEconomia ?? this.metaEconomia,
    );
  }
}
