import 'package:cloud_firestore/cloud_firestore.dart';

const defaultCategories = <String>[
  'alimentação',
  'transporte',
  'lazer',
  'contas',
];

class TransactionModel {
  const TransactionModel({
    required this.id,
    required this.userId,
    required this.valor,
    required this.categoria,
    required this.data,
    required this.descricao,
  });

  final String id;
  final String userId;
  final double valor;
  final String categoria;
  final DateTime data;
  final String descricao;

  factory TransactionModel.fromMap(String id, Map<String, dynamic> data) {
    return TransactionModel(
      id: id,
      userId: data['user_id'] as String? ?? '',
      valor: (data['valor'] as num? ?? 0).toDouble(),
      categoria: data['categoria'] as String? ?? defaultCategories.first,
      data: (data['data'] as Timestamp?)?.toDate() ?? DateTime.now(),
      descricao: data['descricao'] as String? ?? '',
    );
  }

  factory TransactionModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return TransactionModel.fromMap(doc.id, doc.data() ?? <String, dynamic>{});
  }

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'valor': valor,
      'categoria': categoria,
      'data': Timestamp.fromDate(data),
      'descricao': descricao,
    };
  }

  Map<String, dynamic> toFirestore() => toMap();

  TransactionModel copyWith({
    String? id,
    String? userId,
    double? valor,
    String? categoria,
    DateTime? data,
    String? descricao,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      valor: valor ?? this.valor,
      categoria: categoria ?? this.categoria,
      data: data ?? this.data,
      descricao: descricao ?? this.descricao,
    );
  }
}
