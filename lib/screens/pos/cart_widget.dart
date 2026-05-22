import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scms_pro/core/theme/colors.dart';
import 'package:scms_pro/core/utils/rupiah_formatter.dart';
import 'package:scms_pro/providers/cart_provider.dart';
import 'package:scms_pro/widgets/custom_button.dart';

class CartWidget extends StatelessWidget {
  final double? width;
  final String selectedTable;
  final Function(String) onTableChanged;
  final String selectedPaymentMethod;
  final Function(String) onPaymentMethodChanged;
  final VoidCallback onClearCart;
  final VoidCallback onCheckout;

  const CartWidget({
    super.key,
    this.width,
    required this.selectedTable,
    required this.onTableChanged,
    required this.selectedPaymentMethod,
    required this.onPaymentMethodChanged,
    required this.onClearCart,
    required this.onCheckout,
  });

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    final tables = List.generate(10, (i) => 'Meja ${i + 1}');
    final paymentMethods = ['Cash', 'QRIS', 'Debit'];

    return Container(
      width: width ?? 380,
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.darkCard
            : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(-2, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          // Cart Header
          _buildCartHeader(context, cartProvider),

          // Table and Payment Method Selectors
          _buildSelectors(
            context,
            cartProvider,
            tables,
            paymentMethods,
          ),

          // Cart Items List
          Expanded(
            child: cartProvider.items.isEmpty
                ? _buildEmptyCart()
                : _buildCartItemsList(cartProvider),
          ),

          // Cart Summary and Actions
          _buildCartSummary(context, cartProvider),
        ],
      ),
    );
  }

  Widget _buildCartHeader(BuildContext context, CartProvider cartProvider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Colors.grey.withOpacity(0.2),
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.shopping_cart, color: AppColors.emerald),
              const SizedBox(width: 8),
              Text(
                'Keranjang',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.emerald,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${cartProvider.itemCount}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          if (cartProvider.items.isNotEmpty)
            TextButton.icon(
              onPressed: () => _showClearCartDialog(context, cartProvider),
              icon: const Icon(Icons.delete_outline, size: 18),
              label: const Text('Bersihkan'),
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSelectors(
    BuildContext context,
    CartProvider cartProvider,
    List<String> tables,
    List<String> paymentMethods,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Colors.grey.withOpacity(0.1),
          ),
        ),
      ),
      child: Column(
        children: [
          // Table Selector
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.emerald.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.table_restaurant,
                  size: 20,
                  color: AppColors.emerald,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Meja',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: selectedTable,
                  items: tables.map((table) {
                    return DropdownMenuItem(
                      value: table,
                      child: Text(table),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) onTableChanged(value);
                  },
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.darkGrey
                        : AppColors.softGrey,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Discount Slider (only show if has items)
          if (cartProvider.items.isNotEmpty) ...[
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.discount,
                    size: 20,
                    color: Colors.orange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Diskon: ${cartProvider.discount}%',
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                        ),
                      ),
                      Slider(
                        value: cartProvider.discount.toDouble(),
                        min: 0,
                        max: 50,
                        divisions: 50,
                        activeColor: Colors.orange,
                        onChanged: (value) {
                          cartProvider.setDiscount(value.toInt());
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],

          // Payment Method Selector
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.navy.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.payment,
                  size: 20,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Metode',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SegmentedButton<String>(
                  segments: paymentMethods.map((method) {
                    return ButtonSegment(
                      value: method,
                      label: Text(method),
                      icon: Icon(
                        method == 'Cash'
                            ? Icons.money
                            : method == 'QRIS'
                                ? Icons.qr_code
                                : Icons.credit_card,
                        size: 16,
                      ),
                    );
                  }).toList(),
                  selected: {selectedPaymentMethod},
                  onSelectionChanged: (Set<String> newSelection) {
                    onPaymentMethodChanged(newSelection.first);
                  },
                  style: ButtonStyle(
                    backgroundColor: WidgetStateProperty.resolveWith((states) {
                      if (states.contains(WidgetState.selected)) {
                        return AppColors.emerald;
                      }
                      return null;
                    }),
                    foregroundColor: WidgetStateProperty.resolveWith((states) {
                      if (states.contains(WidgetState.selected)) {
                        return Colors.white;
                      }
                      return null;
                    }),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: 80,
            color: Colors.grey.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'Keranjang Kosong',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.grey.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Klik produk untuk menambahkan',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItemsList(CartProvider cartProvider) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: cartProvider.items.length,
      itemBuilder: (context, index) {
        final item = cartProvider.items[index];
        return _buildCartItem(context, cartProvider, item, index);
      },
    );
  }

  Widget _buildCartItem(
    BuildContext context,
    CartProvider cartProvider,
    CartItem item,
    int index,
  ) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 12),
      child: Dismissible(
        key: Key(item.product.id.toString()),
        direction: DismissDirection.endToStart,
        onDismissed: (_) {
          cartProvider.removeItem(index);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${item.product.name} dihapus'),
              duration: const Duration(milliseconds: 500),
              backgroundColor: Colors.red,
            ),
          );
        },
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: Colors.red,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.delete, color: Colors.white),
        ),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.darkGrey
                : AppColors.softGrey,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              // Product Image/Icon
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: AppColors.emerald.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Icon(
                    _getProductIcon(item.product.name),
                    color: AppColors.emerald,
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Product Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.product.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      RupiahFormatter.format(item.product.priceSell),
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.emerald,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              // Quantity Controls
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        cartProvider.updateQuantity(index, item.quantity - 1);
                      },
                      icon: const Icon(Icons.remove, size: 18),
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.all(8),
                      splashRadius: 20,
                    ),
                    Container(
                      width: 30,
                      alignment: Alignment.center,
                      child: Text(
                        item.quantity.toString(),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        cartProvider.updateQuantity(index, item.quantity + 1);
                      },
                      icon: const Icon(Icons.add, size: 18),
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.all(8),
                      splashRadius: 20,
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 12),

              // Subtotal
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    RupiahFormatter.format(item.subtotal),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  GestureDetector(
                    onTap: () =>
                        _showDeleteConfirmation(context, cartProvider, index),
                    child: const Icon(
                      Icons.close,
                      size: 16,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCartSummary(BuildContext context, CartProvider cartProvider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.darkCard
            : Colors.white,
        border: Border(
          top: BorderSide(
            color: Colors.grey.withOpacity(0.2),
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Summary Details
          _buildSummaryRow(
            'Subtotal',
            RupiahFormatter.format(cartProvider.subtotal),
          ),
          if (cartProvider.discount > 0)
            _buildSummaryRow(
              'Diskon (${cartProvider.discount}%)',
              '-${RupiahFormatter.format(cartProvider.discountAmount)}',
              valueColor: Colors.orange,
            ),
          _buildSummaryRow(
            'Pajak (${cartProvider.taxPercent}%)',
            RupiahFormatter.format(cartProvider.taxAmount),
          ),
          const Divider(height: 16, thickness: 1),
          _buildSummaryRow(
            'Total',
            RupiahFormatter.format(cartProvider.total),
            isTotal: true,
          ),

          const SizedBox(height: 16),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  text: 'Batal',
                  onPressed: cartProvider.items.isEmpty
                      ? null
                      : () => _showClearCartDialog(context, cartProvider),
                  isOutlined: true,
                  icon: Icons.close,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: CustomButton(
                  text: 'BAYAR',
                  onPressed: cartProvider.items.isEmpty ? null : onCheckout,
                  backgroundColor: AppColors.emerald,
                  icon: Icons.payment,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value, {
    bool isTotal = false,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isTotal ? 18 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: valueColor ?? (isTotal ? AppColors.emerald : null),
            ),
          ),
        ],
      ),
    );
  }

  void _showClearCartDialog(BuildContext context, CartProvider cartProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bersihkan Keranjang'),
        content: const Text(
            'Apakah Anda yakin ingin menghapus semua item dari keranjang?'),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              cartProvider.clearCart();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Keranjang telah dibersihkan'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Bersihkan'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(
    BuildContext context,
    CartProvider cartProvider,
    int index,
  ) {
    final item = cartProvider.items[index];
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Item'),
        content: Text('Hapus ${item.product.name} dari keranjang?'),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              cartProvider.removeItem(index);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${item.product.name} dihapus'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  IconData _getProductIcon(String productName) {
    final name = productName.toLowerCase();
    if (name.contains('coffee') ||
        name.contains('cappuccino') ||
        name.contains('latte')) {
      return Icons.coffee;
    } else if (name.contains('tea') || name.contains('lemon')) {
      return Icons.emoji_food_beverage;
    } else if (name.contains('fries') || name.contains('snack')) {
      return Icons.fastfood;
    } else if (name.contains('cake') || name.contains('dessert')) {
      return Icons.cake;
    }
    return Icons.restaurant_menu;
  }
}
