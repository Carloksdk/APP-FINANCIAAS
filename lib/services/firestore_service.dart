import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';
import '../models/goal_model.dart';
import '../models/transaction_model.dart';

class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  CollectionReference<Map<String, dynamic>> get _transactions =>
      _firestore.collection('transactions');

  Stream<AppUser?> watchUser(String userId) {
    return _users.doc(userId).snapshots().map((snapshot) {
      final data = snapshot.data();
      if (!snapshot.exists || data == null) return null;
      return AppUser.fromMap(snapshot.id, data);
    });
  }

  Future<void> saveUser(AppUser user) {
    return _users.doc(user.id).set(user.toMap(), SetOptions(merge: true));
  }

  Stream<List<TransactionModel>> watchTransactions(String userId) {
    return _transactions
        .where('user_id', isEqualTo: userId)
        .orderBy('data', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => TransactionModel.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  Future<void> addTransaction(TransactionModel transaction) {
    return _transactions.add(transaction.toMap());
  }

  Future<void> updateTransaction(TransactionModel transaction) {
    return _transactions.doc(transaction.id).update(transaction.toMap());
  }

  Future<void> deleteTransaction(String transactionId) {
    return _transactions.doc(transactionId).delete();
  }

  Future<void> saveGoal(GoalModel goal) {
    return _users.doc(goal.userId).set({
      'meta_economia': goal.valorEconomizar,
    }, SetOptions(merge: true));
  }
}
