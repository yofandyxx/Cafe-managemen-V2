import 'package:flutter/material.dart';
import 'package:scms_pro/core/database/database_helper.dart';
import 'package:scms_pro/models/product_model.dart';
import 'package:scms_pro/models/category_model.dart';

class ProductProvider extends ChangeNotifier {
  List<Product> _products = [];
  List<Category> _categories = [];
  bool _isLoading = false;

  List<Product> get products => _products;
  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;

  Future<void> loadProducts() async {
    debugPrint('📦 [PRODUCT] Loading products...');
    _isLoading = true;
    notifyListeners();
    
    try {
      final db = DatabaseHelper();
      final data = await db.query('products');
      _products = data.map((e) => Product.fromMap(e)).toList();
      debugPrint('✅ [PRODUCT] Loaded ${_products.length} products');
      for (var p in _products) {
        debugPrint('  - ${p.name}: Stock=${p.stock}, MinStock=${p.minStock}, Status=${p.stockStatus}');
      }
    } catch (e) {
      debugPrint('❌ [PRODUCT] Error loading products: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadCategories() async {
    debugPrint('📁 [CATEGORY] Loading categories...');
    try {
      final db = DatabaseHelper();
      final data = await db.query('categories');
      _categories = data.map((e) => Category.fromMap(e)).toList();
      debugPrint('✅ [CATEGORY] Loaded ${_categories.length} categories');
      for (var c in _categories) {
        debugPrint('  - ${c.name} (${c.icon})');
      }
    } catch (e) {
      debugPrint('❌ [CATEGORY] Error loading categories: $e');
    }
    notifyListeners();
  }

  Future<void> addProduct(Product product) async {
    debugPrint('➕ [PRODUCT] Adding product: ${product.name}');
    try {
      final db = DatabaseHelper();
      await db.insert('products', product.toMap());
      debugPrint('✅ [PRODUCT] Product added successfully');
      await loadProducts();
    } catch (e) {
      debugPrint('❌ [PRODUCT] Error adding product: $e');
    }
  }

  Future<void> updateProduct(Product product) async {
    debugPrint('✏️ [PRODUCT] Updating product: ${product.name} (ID: ${product.id})');
    try {
      final db = DatabaseHelper();
      await db.update('products', product.toMap(), product.id!);
      debugPrint('✅ [PRODUCT] Product updated successfully');
      await loadProducts();
    } catch (e) {
      debugPrint('❌ [PRODUCT] Error updating product: $e');
    }
  }

  Future<void> deleteProduct(int id) async {
    debugPrint('🗑️ [PRODUCT] Deleting product ID: $id');
    try {
      final db = DatabaseHelper();
      await db.delete('products', id);
      debugPrint('✅ [PRODUCT] Product deleted successfully');
      await loadProducts();
    } catch (e) {
      debugPrint('❌ [PRODUCT] Error deleting product: $e');
    }
  }

  Future<void> addCategory(Category category) async {
    debugPrint('➕ [CATEGORY] Adding category: ${category.name}');
    try {
      final db = DatabaseHelper();
      await db.insert('categories', category.toMap());
      debugPrint('✅ [CATEGORY] Category added successfully');
      await loadCategories();
    } catch (e) {
      debugPrint('❌ [CATEGORY] Error adding category: $e');
    }
  }

  Future<void> updateCategory(Category category) async {
    debugPrint('✏️ [CATEGORY] Updating category: ${category.name}');
    try {
      final db = DatabaseHelper();
      await db.update('categories', category.toMap(), category.id!);
      debugPrint('✅ [CATEGORY] Category updated successfully');
      await loadCategories();
    } catch (e) {
      debugPrint('❌ [CATEGORY] Error updating category: $e');
    }
  }

  Future<void> deleteCategory(int id) async {
    debugPrint('🗑️ [CATEGORY] Deleting category ID: $id');
    try {
      final db = DatabaseHelper();
      await db.delete('categories', id);
      debugPrint('✅ [CATEGORY] Category deleted successfully');
      await loadCategories();
    } catch (e) {
      debugPrint('❌ [CATEGORY] Error deleting category: $e');
    }
  }

  List<Product> getLowStockProducts() {
    final lowStock = _products.where((p) => p.stock <= p.minStock).toList();
    if (lowStock.isNotEmpty) {
      debugPrint('⚠️ [PRODUCT] Low stock products: ${lowStock.length} items');
    }
    return lowStock;
  }
  
  Product? getProductById(int id) {
    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (e) {
      debugPrint('❌ [PRODUCT] Product with ID $id not found');
      return null;
    }
  }
}