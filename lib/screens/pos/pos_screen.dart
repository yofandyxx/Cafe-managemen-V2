import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scms_pro/core/theme/colors.dart';
import 'package:scms_pro/core/utils/rupiah_formatter.dart';
import 'package:scms_pro/core/utils/invoice_generator.dart';
import 'package:scms_pro/models/product_model.dart';
import 'package:scms_pro/models/transaction_model.dart';
import 'package:scms_pro/models/transaction_item_model.dart';
import 'package:scms_pro/providers/auth_provider.dart';
import 'package:scms_pro/providers/product_provider.dart';
import 'package:scms_pro/providers/cart_provider.dart';
import 'package:scms_pro/providers/transaction_provider.dart';
import 'package:scms_pro/widgets/custom_card.dart';
import 'package:scms_pro/widgets/custom_textfield.dart';
import 'cart_widget.dart';
import 'receipt_dialog.dart';

class POSScreen extends StatefulWidget {
  const POSScreen({super.key});

  @override
  State<POSScreen> createState() => _POSScreenState();
}

class _POSScreenState extends State<POSScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  int? _selectedCategoryId;
  String _selectedTable = 'Meja 1';
  String _selectedPaymentMethod = 'Cash';

  @override
  void initState() {
    super.initState();
    debugPrint('🛒 [POS] Screen initialized');
  }

  @override
  void dispose() {
    _searchController.dispose();
    debugPrint('🛒 [POS] Screen disposed');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);
    final cartProvider = Provider.of<CartProvider>(context);
    
    debugPrint('🔄 [POS] Building - Products: ${productProvider.products.length}, Cart: ${cartProvider.items.length}');

    // Loading state
    if (productProvider.isLoading) {
      debugPrint('⏳ [POS] Waiting for products to load...');
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Memuat produk...'),
          ],
        ),
      );
    }
    
    // Empty state
    if (productProvider.products.isEmpty) {
      debugPrint('⚠️ [POS] No products found!');
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('Belum ada produk', style: TextStyle(fontSize: 16)),
            SizedBox(height: 8),
            Text('Hubungi admin untuk menambah produk', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    List<Product> filteredProducts = productProvider.products.where((product) {
      final matchesSearch = _searchQuery.isEmpty ||
          product.name.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory = _selectedCategoryId == null ||
          product.categoryId == _selectedCategoryId;
      return matchesSearch && matchesCategory;
    }).toList();

    debugPrint('🔍 [POS] Filtered products: ${filteredProducts.length} (Search: "$_searchQuery", Category: $_selectedCategoryId)');

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 720;
        final productsPanel = _buildProductsPanel(
          context,
          productProvider,
          filteredProducts,
          isCompact,
        );
        final cartPanel =
            _buildCartPanel(width: isCompact ? double.infinity : null);

        if (isCompact) {
          return Column(
            children: [
              Expanded(child: productsPanel),
              SizedBox(
                height: 360,
                child: cartPanel,
              ),
            ],
          );
        }

        return Row(
          children: [
            Expanded(flex: 2, child: productsPanel),
            cartPanel,
          ],
        );
      },
    );
  }

  Widget _buildProductsPanel(
    BuildContext context,
    ProductProvider productProvider,
    List<Product> filteredProducts,
    bool isCompact,
  ) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: CustomTextField(
            label: '',
            hint: 'Cari produk...',
            controller: _searchController,
            prefixIcon: const Icon(Icons.search),
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
              debugPrint('🔍 [POS] Search query changed: "$value"');
            },
          ),
        ),
        SizedBox(
          height: 50,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: productProvider.categories.length,
            itemBuilder: (context, index) {
              final category = productProvider.categories[index];
              final isSelected = _selectedCategoryId == category.id;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text('${category.icon} ${category.name}'),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _selectedCategoryId = selected ? category.id : null;
                    });
                    debugPrint('🏷️ [POS] Category filter: ${selected ? category.name : "All"}');
                  },
                  backgroundColor: AppColors.softGrey,
                  selectedColor: AppColors.emerald.withOpacity(0.2),
                  checkmarkColor: AppColors.emerald,
                ),
              );
            },
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isCompact ? 1 : 2,
              childAspectRatio: isCompact ? 1.75 : 0.8,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: filteredProducts.length,
            itemBuilder: (context, index) {
              final product = filteredProducts[index];
              return _buildProductCard(context, product);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCartPanel({double? width}) {
    return CartWidget(
      width: width,
      selectedTable: _selectedTable,
      onTableChanged: (value) {
        setState(() {
          _selectedTable = value;
        });
        debugPrint('🪑 [POS] Table changed to: $value');
      },
      selectedPaymentMethod: _selectedPaymentMethod,
      onPaymentMethodChanged: (value) {
        setState(() {
          _selectedPaymentMethod = value;
        });
        debugPrint('💳 [POS] Payment method changed to: $value');
      },
      onClearCart: () {
        final cartProvider = Provider.of<CartProvider>(context, listen: false);
        debugPrint('🧹 [POS] Clear cart requested');
        _showClearCartDialog(context, cartProvider);
      },
      onCheckout: () {
        final cartProvider = Provider.of<CartProvider>(context, listen: false);
        if (cartProvider.items.isNotEmpty) {
          debugPrint('💳 [POS] Checkout initiated. Total items: ${cartProvider.items.length}, Total amount: ${cartProvider.total}');
          _processPayment(context, cartProvider);
        } else {
          debugPrint('⚠️ [POS] Checkout aborted: Cart is empty');
        }
      },
    );
  }

  Widget _buildProductCard(BuildContext context, Product product) {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    
    // Cek stok untuk disable button
    final isOutOfStock = product.stock <= 0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      child: CustomCard(
        onTap: isOutOfStock ? null : () => _addProductToCart(context, cartProvider, product),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image Placeholder
            Container(
              height: 80,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.softGrey,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Icon(
                  _getProductIcon(product.name),
                  size: 40,
                  color: isOutOfStock ? Colors.grey : AppColors.emerald,
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Product Name
            Text(
              product.name,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: isOutOfStock ? Colors.grey : null,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),

            // Product Price
            Text(
              RupiahFormatter.format(product.priceSell),
              style: TextStyle(
                color: isOutOfStock ? Colors.grey : AppColors.emerald,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),

            // Stock Status Badge
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: isOutOfStock
                        ? Colors.red.withOpacity(0.2)
                        : product.stockStatus == 'Aman'
                            ? Colors.green.withOpacity(0.2)
                            : product.stockStatus == 'Hampir Habis'
                                ? Colors.orange.withOpacity(0.2)
                                : Colors.red.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isOutOfStock ? 'Habis' : product.stockStatus,
                    style: TextStyle(
                      fontSize: 10,
                      color: isOutOfStock
                          ? Colors.red
                          : product.stockStatus == 'Aman'
                              ? Colors.green
                              : product.stockStatus == 'Hampir Habis'
                                  ? Colors.orange
                                  : Colors.red,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Stok: ${product.stock}',
                    style: TextStyle(
                      fontSize: 10,
                      color: isOutOfStock ? Colors.red : Colors.grey,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: isOutOfStock ? null : () => _addProductToCart(context, cartProvider, product),
                icon: Icon(isOutOfStock ? Icons.block : Icons.add_shopping_cart, size: 16),
                label: Text(isOutOfStock ? 'Habis' : 'Tambah'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isOutOfStock ? Colors.grey : AppColors.emerald,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addProductToCart(
    BuildContext context,
    CartProvider cartProvider,
    Product product,
  ) {
    debugPrint('➕ [POS] Adding to cart: ${product.name} (Stock: ${product.stock})');
    
    final added = cartProvider.addItem(product);
    
    if (added) {
      debugPrint('✅ [POS] Product added successfully: ${product.name}');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${product.name} ditambahkan ke keranjang'),
          backgroundColor: AppColors.success,
          duration: const Duration(milliseconds: 500),
        ),
      );
    } else {
      debugPrint('❌ [POS] Failed to add product: ${product.name} (Out of stock)');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Stok ${product.name} tidak mencukupi'),
          backgroundColor: Colors.orange,
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  IconData _getProductIcon(String productName) {
    final name = productName.toLowerCase();
    if (name.contains('coffee') ||
        name.contains('cappuccino') ||
        name.contains('latte') ||
        name.contains('espresso')) {
      return Icons.coffee;
    } else if (name.contains('tea') || name.contains('lemon') || name.contains('matcha')) {
      return Icons.emoji_food_beverage;
    } else if (name.contains('fries') || name.contains('snack') || name.contains('kentang')) {
      return Icons.fastfood;
    } else if (name.contains('cake') || name.contains('dessert') || name.contains('chocolate')) {
      return Icons.cake;
    } else if (name.contains('sandwich') || name.contains('burger')) {
      return Icons.lunch_dining;
    }
    return Icons.restaurant_menu;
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
              debugPrint('🧹 [POS] Clearing cart via dialog');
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

  Future<void> _processPayment(
      BuildContext context, CartProvider cartProvider) async {
    debugPrint('💳 [POS] Processing payment...');
    
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final transactionProvider =
        Provider.of<TransactionProvider>(context, listen: false);
    final productProvider =
        Provider.of<ProductProvider>(context, listen: false);
    
    final currentUser = authProvider.currentUser;
    
    if (currentUser == null) {
      debugPrint('❌ [POS] No user logged in!');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sesi login tidak ditemukan. Silakan login ulang.'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    debugPrint('👤 [POS] Cashier: ${currentUser.name}');
    debugPrint('🪑 [POS] Table: $_selectedTable');
    debugPrint('💳 [POS] Payment method: $_selectedPaymentMethod');
    debugPrint('💰 [POS] Subtotal: ${cartProvider.subtotal}');
    debugPrint('🏷️ [POS] Discount: ${cartProvider.discount}% (${cartProvider.discountAmount})');
    debugPrint('📊 [POS] Tax: ${cartProvider.taxPercent}% (${cartProvider.taxAmount})');
    debugPrint('💵 [POS] Total: ${cartProvider.total}');

    final transaction = Transaction(
      invoiceNumber: InvoiceGenerator.generate(),
      date: DateTime.now().toIso8601String(),
      cashier: currentUser.name,
      tableNumber: _selectedTable,
      subtotal: cartProvider.subtotal,
      discount: cartProvider.discount,
      tax: cartProvider.taxAmount,
      total: cartProvider.total,
      paymentMethod: _selectedPaymentMethod,
    );

    final items = cartProvider.items.map((item) {
      return TransactionItem(
        productName: item.product.name,
        qty: item.quantity,
        price: item.product.priceSell,
        subtotal: item.subtotal,
        transactionId: 0,
      );
    }).toList();
    
    final receiptItems = List<CartItem>.from(cartProvider.items);

    // Show loading indicator
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    final result = await transactionProvider.saveTransaction(transaction, items);

    // Close loading dialog
    if (!mounted) return;
    Navigator.pop(context);

    if (result['success']) {
      debugPrint('✅ [POS] Transaction saved! ID: ${result['id']}');
      
      // Update stock for each product
      for (final cartItem in cartProvider.items) {
        final product = cartItem.product;
        final newStock = product.stock - cartItem.quantity;
        
        if (product.id == null) {
          debugPrint('⚠️ [POS] Product ID is null for ${product.name}, skipping stock update');
          continue;
        }
        
        debugPrint('📦 [POS] Updating stock: ${product.name} (${product.stock} -> ${newStock >= 0 ? newStock : 0})');
        
        await productProvider.updateProduct(
          Product(
            id: product.id,
            name: product.name,
            priceBuy: product.priceBuy,
            priceSell: product.priceSell,
            stock: newStock < 0 ? 0 : newStock,
            minStock: product.minStock,
            categoryId: product.categoryId,
            image: product.image,
            barcode: product.barcode,
            description: product.description,
          ),
        );
      }

      if (!context.mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => ReceiptDialog(
          transaction: transaction,
          items: receiptItems,
          transactionId: result['id'],
        ),
      );
      cartProvider.clearCart();
      debugPrint('✅ [POS] Payment completed successfully!');
    } else {
      debugPrint('❌ [POS] Payment failed: ${result['error']}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memproses pembayaran: ${result['error']}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}