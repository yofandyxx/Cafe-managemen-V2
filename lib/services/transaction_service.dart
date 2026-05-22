import 'package:scms_pro/core/database/database_helper.dart';
import 'package:scms_pro/models/transaction_model.dart';
import 'package:scms_pro/models/transaction_item_model.dart';
import 'package:scms_pro/services/product_service.dart';

class TransactionService {
  final DatabaseHelper _db = DatabaseHelper();
  final ProductService _productService = ProductService();

  Future<Map<String, dynamic>> saveTransaction({
    required Transaction transaction,
    required List<TransactionItem> items,
  }) async {
    int? transactionId;
    bool success = true;
    String errorMessage = '';

    try {
      await _db.database.then((database) async {
        await database.transaction((txn) async {
          // Insert transaction
          transactionId = await txn.insert('transactions', transaction.toMap());

          // Insert items and update stock
          for (var item in items) {
            item.transactionId = transactionId!;
            await txn.insert('transaction_items', item.toMap());

            // Update product stock
            await _productService.reduceStock(
              await _getProductIdByName(item.productName),
              item.qty,
            );
          }
        });
      });
    } catch (e) {
      success = false;
      errorMessage = e.toString();
    }

    return {
      'success': success,
      'id': transactionId,
      'error': errorMessage,
    };
  }

  Future<int> _getProductIdByName(String productName) async {
    final products = await _productService.getAllProducts();
    final product = products.firstWhere((p) => p.name == productName);
    return product.id!;
  }

  Future<List<Transaction>> getAllTransactions() async {
    final data = await _db.query('transactions');
    return data.map((e) => Transaction.fromMap(e)).toList();
  }

  Future<Transaction?> getTransactionById(int id) async {
    final data = await _db.queryWhere('transactions', 'id = ?', [id]);
    if (data.isNotEmpty) {
      return Transaction.fromMap(data.first);
    }
    return null;
  }

  Future<Transaction?> getTransactionByInvoice(String invoiceNumber) async {
    final data = await _db
        .queryWhere('transactions', 'invoice_number = ?', [invoiceNumber]);
    if (data.isNotEmpty) {
      return Transaction.fromMap(data.first);
    }
    return null;
  }

  Future<List<TransactionItem>> getTransactionItems(int transactionId) async {
    final data = await _db
        .queryWhere('transaction_items', 'transaction_id = ?', [transactionId]);
    return data.map((e) => TransactionItem.fromMap(e)).toList();
  }

  Future<List<Transaction>> getTransactionsByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final startStr = startDate.toIso8601String();
    final endStr = endDate.add(const Duration(days: 1)).toIso8601String();
    final data = await _db.queryWhere(
      'transactions',
      'date BETWEEN ? AND ?',
      [startStr, endStr],
    );
    return data.map((e) => Transaction.fromMap(e)).toList();
  }

  Future<List<Transaction>> getTodayTransactions() async {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final data =
        await _db.queryWhere('transactions', 'date LIKE ?', ['$today%']);
    return data.map((e) => Transaction.fromMap(e)).toList();
  }

  Future<int> getTodayRevenue() async {
    final transactions = await getTodayTransactions();
    return transactions.fold<int>(0, (sum, t) => sum + t.total);
  }

  Future<int> deleteTransaction(int id) async {
    return await _db.delete('transactions', id);
  }

  Future<Map<String, dynamic>> getTransactionSummary() async {
    final transactions = await getAllTransactions();
    final today = DateTime.now().toIso8601String().substring(0, 10);

    final todayTransactions =
        transactions.where((t) => t.date.startsWith(today)).toList();
    final todayRevenue = todayTransactions.fold(0, (sum, t) => sum + t.total);
    final totalRevenue = transactions.fold(0, (sum, t) => sum + t.total);
    final averageTransaction =
        transactions.isEmpty ? 0 : totalRevenue / transactions.length;

    return {
      'total_transactions': transactions.length,
      'total_revenue': totalRevenue,
      'today_transactions': todayTransactions.length,
      'today_revenue': todayRevenue,
      'average_transaction': averageTransaction,
    };
  }
}
