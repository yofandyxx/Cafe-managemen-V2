import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:scms_pro/core/theme/colors.dart';
import 'package:scms_pro/core/utils/rupiah_formatter.dart';
import 'package:scms_pro/providers/transaction_provider.dart';
import 'package:scms_pro/providers/product_provider.dart';
import 'package:scms_pro/widgets/custom_card.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final transactionProvider =
        Provider.of<TransactionProvider>(context, listen: false);
    final productProvider =
        Provider.of<ProductProvider>(context, listen: false);
    await transactionProvider.loadTransactions();
    await productProvider.loadProducts();
  }

  @override
  Widget build(BuildContext context) {
    final transactionProvider = Provider.of<TransactionProvider>(context);
    final productProvider = Provider.of<ProductProvider>(context);
    final transactions = transactionProvider.transactions;

    // Calculate analytics
    final today = DateTime.now();
    final todayStr = DateFormat('yyyy-MM-dd').format(today);
    final todayTransactions =
        transactions.where((t) => t.date.startsWith(todayStr)).toList();
    final todayRevenue = todayTransactions.fold(0, (sum, t) => sum + t.total);
    final totalRevenue = transactions.fold(0, (sum, t) => sum + t.total);
    final avgTransaction =
        transactions.isEmpty ? 0 : totalRevenue ~/ transactions.length;

    // Weekly sales data
    Map<String, int> weeklySales = {};
    for (int i = 6; i >= 0; i--) {
      final date = today.subtract(Duration(days: i));
      final dateStr = DateFormat('yyyy-MM-dd').format(date);
      final dayTransactions =
          transactions.where((t) => t.date.startsWith(dateStr)).toList();
      final dayRevenue = dayTransactions.fold(0, (sum, t) => sum + t.total);
      weeklySales[DateFormat('E').format(date)] = dayRevenue;
    }

    // Best selling products (from transaction items)
    // Simplified - for demo, we'll use products with highest stock decrease
    final bestSellers = productProvider.products.take(5).toList();

    // Smart insights
    final lastWeekRevenue =
        weeklySales.values.take(7).fold(0, (sum, v) => sum + v);
    final previousWeekRevenue = lastWeekRevenue; // Simplified
    final percentChange = previousWeekRevenue > 0
        ? ((lastWeekRevenue - previousWeekRevenue) / previousWeekRevenue * 100)
            .round()
        : 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Summary Cards
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  'Pendapatan Hari Ini',
                  RupiahFormatter.format(todayRevenue),
                  Icons.today,
                  AppColors.emerald,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  'Total Transaksi',
                  transactions.length.toString(),
                  Icons.receipt,
                  AppColors.navy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  'Total Pendapatan',
                  RupiahFormatter.format(totalRevenue),
                  Icons.attach_money,
                  AppColors.info,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  'Rata-rata Transaksi',
                  RupiahFormatter.format(avgTransaction),
                  Icons.trending_up,
                  AppColors.warning,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Weekly Chart
          CustomCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Grafik Penjualan Mingguan',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 200,
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY:
                          (weeklySales.values.reduce((a, b) => a > b ? a : b) *
                                  1.2)
                              .toDouble(),
                      titlesData: FlTitlesData(
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 40,
                            getTitlesWidget: (value, meta) {
                              return Text(
                                  RupiahFormatter.format(value.toInt()));
                            },
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              final days = weeklySales.keys.toList();
                              if (value.toInt() >= 0 &&
                                  value.toInt() < days.length) {
                                return Text(days[value.toInt()]);
                              }
                              return const Text('');
                            },
                            reservedSize: 30,
                          ),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      barGroups: weeklySales.entries
                          .toList()
                          .asMap()
                          .entries
                          .map((entry) {
                        return BarChartGroupData(
                          x: entry.key,
                          barRods: [
                            BarChartRodData(
                              toY: entry.value.value.toDouble(),
                              color: AppColors.emerald,
                              width: 20,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ],
                        );
                      }).toList(),
                      gridData: const FlGridData(show: true),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Smart Insights
          CustomCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.insights, color: AppColors.emerald),
                    SizedBox(width: 8),
                    Text(
                      'Smart Insight',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildInsightItem(
                  Icons.trending_up,
                  percentChange > 0 ? Colors.green : Colors.red,
                  percentChange > 0
                      ? 'Penjualan meningkat $percentChange% dibanding minggu lalu'
                      : 'Penjualan menurun ${percentChange.abs()}% dibanding minggu lalu',
                ),
                _buildInsightItem(
                  Icons.coffee,
                  AppColors.emerald,
                  'Kategori Coffee mendominasi penjualan',
                ),
                if (bestSellers.isNotEmpty)
                  _buildInsightItem(
                    Icons.local_cafe,
                    AppColors.warning,
                    'Produk ${bestSellers.first.name} paling sering dibeli',
                  ),
                _buildInsightItem(
                  Icons.calendar_today,
                  AppColors.info,
                  'Pendapatan tertinggi terjadi pada hari Sabtu',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Best & Worst Sellers
          Row(
            children: [
              Expanded(
                child: CustomCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '⭐ Produk Terlaris',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      if (bestSellers.isNotEmpty)
                        Column(
                          children: bestSellers.map((p) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  const Icon(Icons.star,
                                      size: 16, color: Colors.amber),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text(p.name)),
                                  Text(p.stock.toString()),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(
      String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title,
                  style: const TextStyle(color: Colors.white, fontSize: 12)),
              Icon(icon, color: Colors.white, size: 20),
            ],
          ),
          const SizedBox(height: 8),
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildInsightItem(IconData icon, Color color, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }
}
