import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:scms_pro/core/theme/colors.dart';
import 'package:scms_pro/core/utils/rupiah_formatter.dart';
import 'package:scms_pro/models/transaction_item_model.dart';
import 'package:scms_pro/providers/transaction_provider.dart';
import 'package:scms_pro/widgets/custom_card.dart';

class TransactionDetailScreen extends StatefulWidget {
  final int transactionId;
  final String invoiceNumber;

  const TransactionDetailScreen({
    super.key,
    required this.transactionId,
    required this.invoiceNumber,
  });

  @override
  State<TransactionDetailScreen> createState() =>
      _TransactionDetailScreenState();
}

class _TransactionDetailScreenState extends State<TransactionDetailScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await Provider.of<TransactionProvider>(context, listen: false)
        .loadTransactions();
  }

  @override
  Widget build(BuildContext context) {
    final transactionProvider = Provider.of<TransactionProvider>(context);
    final matches = transactionProvider.transactions.where(
      (t) => t.id == widget.transactionId,
    );
    if (matches.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.invoiceNumber)),
        body: const Center(child: Text('Transaksi tidak ditemukan')),
      );
    }
    final transaction = matches.first;

    return Scaffold(
      appBar: AppBar(title: Text(widget.invoiceNumber)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Transaction Info
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Informasi Transaksi',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  _infoRow('Nomor Invoice', widget.invoiceNumber),
                  _infoRow(
                    'Tanggal',
                    DateFormat(
                      'dd/MM/yyyy HH:mm:ss',
                    ).format(DateTime.parse(transaction.date)),
                  ),
                  _infoRow('Kasir', transaction.cashier),
                  _infoRow('Meja', transaction.tableNumber),
                  _infoRow('Metode Pembayaran', transaction.paymentMethod),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Items
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Item Pesanan',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  FutureBuilder<List<TransactionItem>>(
                    future: transactionProvider.getTransactionItems(
                      widget.transactionId,
                    ),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final items = snapshot.data!;
                      return Column(
                        children: items.map((item) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Text('${item.qty}x'),
                                const SizedBox(width: 12),
                                Expanded(child: Text(item.productName)),
                                Text(RupiahFormatter.format(item.subtotal)),
                              ],
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Summary
            CustomCard(
              child: Column(
                children: [
                  _summaryRow(
                    'Subtotal',
                    RupiahFormatter.format(transaction.subtotal),
                  ),
                  _summaryRow(
                    'Diskon',
                    '-${RupiahFormatter.format((transaction.subtotal * transaction.discount) ~/ 100)}',
                  ),
                  _summaryRow('Pajak', RupiahFormatter.format(transaction.tax)),
                  const Divider(),
                  _summaryRow(
                    'Total',
                    RupiahFormatter.format(transaction.total),
                    isTotal: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          const Text(': '),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal ? AppColors.emerald : null,
            ),
          ),
        ],
      ),
    );
  }
}
