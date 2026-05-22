import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:scms_pro/core/database/database_helper.dart';
import 'package:scms_pro/models/transaction_model.dart';
import 'package:scms_pro/models/transaction_item_model.dart';

class AnalyticsProvider extends ChangeNotifier {
  List<Transaction> _transactions = [];
  List<Map<String, dynamic>> _weeklySales = [];
  Map<String, int> _categorySales = {};
  List<Map<String, dynamic>> _bestSellers = [];
  List<Map<String, dynamic>> _worstSellers = [];
  String _smartInsight = '';
  bool _isLoading = false;

  List<Transaction> get transactions => _transactions;
  List<Map<String, dynamic>> get weeklySales => _weeklySales;
  Map<String, int> get categorySales => _categorySales;
  List<Map<String, dynamic>> get bestSellers => _bestSellers;
  List<Map<String, dynamic>> get worstSellers => _worstSellers;
  String get smartInsight => _smartInsight;
  bool get isLoading => _isLoading;

  int get totalRevenue {
    return _transactions.fold(0, (sum, t) => sum + t.total);
  }

  int get totalTransactions {
    return _transactions.length;
  }

  double get averageTransaction {
    if (_transactions.isEmpty) return 0;
    return totalRevenue / _transactions.length;
  }

  int get todayRevenue {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final todayTransactions =
        _transactions.where((t) => t.date.startsWith(today)).toList();
    return todayTransactions.fold(0, (sum, t) => sum + t.total);
  }

  int get todayTransactionsCount {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    return _transactions.where((t) => t.date.startsWith(today)).length;
  }

  Future<void> loadAnalytics() async {
    setState(true);
    await _loadTransactions();
    await _calculateWeeklySales();
    await _calculateCategorySales();
    await _calculateBestSellers();
    await _generateSmartInsight();
    setState(false);
  }

  void setState(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  Future<void> _loadTransactions() async {
    final db = DatabaseHelper();
    final data = await db.query('transactions');
    _transactions = data.map((e) => Transaction.fromMap(e)).toList();
    _transactions.sort((a, b) => b.date.compareTo(a.date));
  }

  Future<void> _calculateWeeklySales() async {
    _weeklySales.clear();
    final now = DateTime.now();

    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dateStr = DateFormat('yyyy-MM-dd').format(date);
      final dayName = DateFormat('E').format(date);

      final dayTransactions =
          _transactions.where((t) => t.date.startsWith(dateStr)).toList();
      final dayRevenue = dayTransactions.fold(0, (sum, t) => sum + t.total);

      _weeklySales.add({
        'day': dayName,
        'revenue': dayRevenue,
        'date': dateStr,
      });
    }
    notifyListeners();
  }

  Future<void> _calculateCategorySales() async {
    _categorySales.clear();
    final db = DatabaseHelper();

    // Get all transaction items
    final itemsData = await db.query('transaction_items');
    final items = itemsData.map((e) => TransactionItem.fromMap(e)).toList();

    // Get products with categories
    final productsData = await db.query('products');
    final categoriesData = await db.query('categories');

    for (var item in items) {
      final product = productsData.firstWhere(
        (p) => p['name'] == item.productName,
        orElse: () => {},
      );
      if (product.isNotEmpty) {
        final category = categoriesData.firstWhere(
          (c) => c['id'] == product['category_id'],
          orElse: () => {},
        );
        if (category.isNotEmpty) {
          final categoryName = category['name'] as String;
          _categorySales[categoryName] =
              (_categorySales[categoryName] ?? 0) + item.subtotal;
        }
      }
    }
    notifyListeners();
  }

  Future<void> _calculateBestSellers() async {
    _bestSellers.clear();
    _worstSellers.clear();

    final db = DatabaseHelper();
    final itemsData = await db.query('transaction_items');
    final items = itemsData.map((e) => TransactionItem.fromMap(e)).toList();

    // Aggregate sales by product
    Map<String, int> productSales = {};
    for (var item in items) {
      productSales[item.productName] =
          (productSales[item.productName] ?? 0) + item.qty;
    }

    // Convert to list and sort
    final sortedProducts = productSales.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    _bestSellers = sortedProducts
        .take(5)
        .map((e) => {
              'name': e.key,
              'quantity': e.value,
            })
        .toList();

    _worstSellers = sortedProducts.reversed
        .take(5)
        .map((e) => {
              'name': e.key,
              'quantity': e.value,
            })
        .toList();

    notifyListeners();
  }

  Future<void> _generateSmartInsight() async {
    final List<String> insights = [];

    // Compare with last week
    if (_weeklySales.length >= 14) {
      final thisWeekRevenue = _weeklySales
          .take(7)
          .fold<int>(0, (sum, day) => sum + (day['revenue'] as int));
      final lastWeekRevenue = _weeklySales
          .skip(7)
          .take(7)
          .fold<int>(0, (sum, day) => sum + (day['revenue'] as int));

      if (lastWeekRevenue > 0) {
        final percentChange =
            ((thisWeekRevenue - lastWeekRevenue) / lastWeekRevenue * 100)
                .round();
        if (percentChange > 0) {
          insights.add(
              '📈 Penjualan meningkat $percentChange% dibanding minggu lalu');
        } else if (percentChange < 0) {
          insights.add(
              '📉 Penjualan menurun ${percentChange.abs()}% dibanding minggu lalu');
        } else {
          insights.add('➡️ Penjualan stabil dibanding minggu lalu');
        }
      }
    }

    // Best category
    if (_categorySales.isNotEmpty) {
      final bestCategory =
          _categorySales.entries.reduce((a, b) => a.value > b.value ? a : b);
      insights.add('☕ Kategori ${bestCategory.key} mendominasi penjualan');
    }

    // Best product
    if (_bestSellers.isNotEmpty) {
      insights.add(
          '⭐ ${_bestSellers.first['name']} adalah produk paling sering dibeli');
    }

    // Best day
    final Map<String, int> daySales = {};
    for (var transaction in _transactions) {
      final date = DateTime.parse(transaction.date);
      final dayName = DateFormat('EEEE').format(date);
      daySales[dayName] = (daySales[dayName] ?? 0) + transaction.total;
    }
    if (daySales.isNotEmpty) {
      final bestDay =
          daySales.entries.reduce((a, b) => a.value > b.value ? a : b);
      insights.add('📅 Pendapatan tertinggi terjadi pada hari ${bestDay.key}');
    }

    // Low stock warning
    final db = DatabaseHelper();
    final productsData = await db.query('products');
    final lowStockCount = productsData
        .where((p) => (p['stock'] as int) <= (p['min_stock'] as int))
        .length;
    if (lowStockCount > 0) {
      insights.add(
          '⚠️ $lowStockCount produk dengan stok hampir habis, segera restock!');
    }

    _smartInsight = insights.isNotEmpty
        ? insights.join('\n')
        : 'Tidak ada insight yang tersedia';
    notifyListeners();
  }

  List<Map<String, dynamic>> getChartData() {
    return _weeklySales;
  }
}
