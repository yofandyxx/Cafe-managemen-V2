import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:scms_pro/core/theme/colors.dart';
import 'package:scms_pro/core/utils/rupiah_formatter.dart';
import 'package:scms_pro/models/transaction_model.dart';
import 'package:scms_pro/providers/cart_provider.dart';
import 'package:scms_pro/widgets/custom_button.dart';

class ReceiptDialog extends StatelessWidget {
  final Transaction transaction;
  final List<CartItem> items;
  final int transactionId;

  const ReceiptDialog({
    super.key,
    required this.transaction,
    required this.items,
    required this.transactionId,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm:ss');

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: 350,
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            const Icon(Icons.check_circle, size: 60, color: AppColors.success),
            const SizedBox(height: 12),
            const Text(
              'Pembayaran Berhasil!',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.softGrey,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    '${transaction.invoiceNumber}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(dateFormat.format(DateTime.parse(transaction.date))),
                  Text('Kasir: ${transaction.cashier}'),
                  Text('Meja: ${transaction.tableNumber}'),
                ],
              ),
            ),
            const Divider(height: 20),
            // Items
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 300),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Text('${item.quantity}x'),
                          const SizedBox(width: 8),
                          Expanded(child: Text(item.product.name)),
                          Text(RupiahFormatter.format(item.subtotal)),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
            const Divider(height: 20),
            _buildSummaryRow('Subtotal', RupiahFormatter.format(transaction.subtotal)),
            _buildSummaryRow('Diskon', '-${RupiahFormatter.format((transaction.subtotal * transaction.discount) ~/ 100)}'),
            _buildSummaryRow('Pajak', RupiahFormatter.format(transaction.tax)),
            const SizedBox(height: 8),
            _buildSummaryRow(
              'TOTAL',
              RupiahFormatter.format(transaction.total),
              isTotal: true,
            ),
            const SizedBox(height: 8),
            Text(
              'Metode: ${transaction.paymentMethod}',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 20),
            CustomButton(
              text: 'CETAK STRUK',
              onPressed: () {
                // TODO: Implement PDF print
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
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