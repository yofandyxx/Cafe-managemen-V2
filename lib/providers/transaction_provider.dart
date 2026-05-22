import 'package:flutter/material.dart';
import 'package:scms_pro/core/database/database_helper.dart';
import 'package:scms_pro/models/transaction_model.dart';
import 'package:scms_pro/models/transaction_item_model.dart';

class TransactionProvider extends ChangeNotifier {
  List<Transaction> _transactions = [];
  final List<TransactionItem> _currentItems = [];

  List<Transaction> get transactions => _transactions;
  List<TransactionItem> get currentItems => _currentItems;

  Future<void> loadTransactions() async {
    final db = DatabaseHelper();
    final data = await db.query('transactions');
    _transactions = data.map((e) => Transaction.fromMap(e)).toList();
    _transactions.sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
  }

  Future<Map<String, dynamic>> saveTransaction(
    Transaction transaction,
    List<TransactionItem> items,
  ) async {
    final db = DatabaseHelper();
    int? transactionId;

    try {
      await db.database.then((database) async {
        await database.transaction((txn) async {
          transactionId = await txn.insert('transactions', transaction.toMap());
          for (var item in items) {
            item.transactionId = transactionId!;
            await txn.insert('transaction_items', item.toMap());
          }
        });
      });

      await loadTransactions();
      return {'success': true, 'id': transactionId, 'error': null};
    } catch (e) {
      return {'success': false, 'id': transactionId, 'error': e.toString()};
    }
  }

  Future<List<TransactionItem>> getTransactionItems(int transactionId) async {
    final db = DatabaseHelper();
    final data = await db.queryWhere(
      'transaction_items',
      'transaction_id = ?',
      [transactionId],
    );
    return data.map((e) => TransactionItem.fromMap(e)).toList();
  }

  Future<List<Transaction>> filterTransactions(
      DateTime start, DateTime end) async {
    final db = DatabaseHelper();
    final data = await db.queryWhere(
      'transactions',
      'date BETWEEN ? AND ?',
      [start.toIso8601String(), end.toIso8601String()],
    );
    return data.map((e) => Transaction.fromMap(e)).toList();
  }
}
