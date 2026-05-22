import 'package:flutter/material.dart';
import 'package:scms_pro/models/product_model.dart';

class CartItem {
  Product product;
  int quantity;

  CartItem({
    required this.product,
    required this.quantity,
  });

  int get subtotal => product.priceSell * quantity;
}

class CartProvider extends ChangeNotifier {
  List<CartItem> _items = [];
  int _discount = 0;
  int _taxPercent = 10;

  List<CartItem> get items => _items;
  int get discount => _discount;
  int get taxPercent => _taxPercent;

  int get subtotal {
    return _items.fold(0, (sum, item) => sum + item.subtotal);
  }

  int get discountAmount {
    return (subtotal * _discount) ~/ 100;
  }

  int get taxAmount {
    int afterDiscount = subtotal - discountAmount;
    return (afterDiscount * _taxPercent) ~/ 100;
  }

  int get total {
    return subtotal - discountAmount + taxAmount;
  }

  int get itemCount {
    return _items.fold(0, (sum, item) => sum + item.quantity);
  }

  /// Menambahkan item ke keranjang dengan pengecekan stok
  /// Returns: true jika berhasil, false jika stok habis/tidak mencukupi
  bool addItem(Product product) {
    debugPrint('🛒 [CART] Attempting to add product: ${product.name}, Stock: ${product.stock}');
    
    // Cek stok produk
    if (product.stock <= 0) {
      debugPrint('❌ [CART] Failed: Product ${product.name} is out of stock!');
      return false;
    }
    
    final existingIndex = _items.indexWhere(
      (item) => item.product.id == product.id,
    );

    if (existingIndex != -1) {
      // Produk sudah ada di keranjang, cek stok untuk penambahan quantity
      final currentQty = _items[existingIndex].quantity;
      if (currentQty + 1 > product.stock) {
        debugPrint('❌ [CART] Failed: Not enough stock for ${product.name}. Current: $currentQty, Stock: ${product.stock}');
        return false;
      }
      _items[existingIndex].quantity++;
      debugPrint('✅ [CART] Increased quantity for ${product.name} to ${_items[existingIndex].quantity}');
    } else {
      // Produk baru
      _items.add(CartItem(product: product, quantity: 1));
      debugPrint('✅ [CART] Added new product: ${product.name} (Qty: 1)');
    }
    
    debugPrint('📊 [CART] Cart now has ${_items.length} items, total quantity: $itemCount');
    notifyListeners();
    return true;
  }

  void updateQuantity(int index, int quantity) {
    debugPrint('🔄 [CART] Updating quantity for item $index to $quantity');
    
    if (quantity <= 0) {
      final removedProduct = _items[index].product.name;
      _items.removeAt(index);
      debugPrint('🗑️ [CART] Removed product: $removedProduct');
    } else {
      final product = _items[index].product;
      if (quantity <= product.stock) {
        _items[index].quantity = quantity;
        debugPrint('✅ [CART] Updated quantity to $quantity for ${product.name}');
      } else {
        // Jika melebihi stok, set ke stok maksimal
        _items[index].quantity = product.stock;
        debugPrint('⚠️ [CART] Quantity limited to stock (${product.stock}) for ${product.name}');
      }
    }
    notifyListeners();
  }

  void removeItem(int index) {
    final removedProduct = _items[index].product.name;
    _items.removeAt(index);
    debugPrint('🗑️ [CART] Removed item: $removedProduct (index: $index)');
    notifyListeners();
  }

  void setDiscount(int percent) {
    final newDiscount = percent.clamp(0, 50);
    debugPrint('🏷️ [CART] Discount changed from $_discount% to $newDiscount%');
    _discount = newDiscount;
    notifyListeners();
  }

  void setTaxPercent(int percent) {
    debugPrint('📊 [CART] Tax percentage changed from $_taxPercent% to $percent%');
    _taxPercent = percent;
    notifyListeners();
  }

  void clearCart() {
    final itemCount = _items.length;
    _items.clear();
    _discount = 0;
    debugPrint('🧹 [CART] Cart cleared (removed $itemCount items)');
    notifyListeners();
  }

  /// Untuk debugging: print isi cart
  void debugPrintCart() {
    debugPrint('=' * 50);
    debugPrint('📋 CART CONTENTS:');
    for (int i = 0; i < _items.length; i++) {
      final item = _items[i];
      debugPrint('  ${i+1}. ${item.product.name} - Qty: ${item.quantity} - Subtotal: ${item.subtotal}');
    }
    debugPrint('📊 Summary: Subtotal: $subtotal, Discount: $discountAmount, Tax: $taxAmount, Total: $total');
    debugPrint('=' * 50);
  }
}