import 'package:scms_pro/core/database/database_helper.dart';
import 'package:scms_pro/models/product_model.dart';
import 'package:scms_pro/models/category_model.dart';

class ProductService {
  final DatabaseHelper _db = DatabaseHelper();

  // Product CRUD
  Future<List<Product>> getAllProducts() async {
    final data = await _db.query('products');
    return data.map((e) => Product.fromMap(e)).toList();
  }

  Future<Product?> getProductById(int id) async {
    final data = await _db.queryWhere('products', 'id = ?', [id]);
    if (data.isNotEmpty) {
      return Product.fromMap(data.first);
    }
    return null;
  }

  Future<List<Product>> getProductsByCategory(int categoryId) async {
    final data = await _db.queryWhere('products', 'category_id = ?', [categoryId]);
    return data.map((e) => Product.fromMap(e)).toList();
  }

  Future<int> addProduct(Product product) async {
    return await _db.insert('products', product.toMap());
  }

  Future<int> updateProduct(Product product) async {
    return await _db.update('products', product.toMap(), product.id!);
  }

  Future<int> deleteProduct(int id) async {
    return await _db.delete('products', id);
  }

  Future<int> updateStock(int productId, int newStock) async {
    final product = await getProductById(productId);
    if (product != null) {
      product.stock = newStock;
      return await updateProduct(product);
    }
    return 0;
  }

  Future<bool> reduceStock(int productId, int quantity) async {
    final product = await getProductById(productId);
    if (product != null && product.stock >= quantity) {
      product.stock -= quantity;
      await updateProduct(product);
      return true;
    }
    return false;
  }

  Future<List<Product>> getLowStockProducts() async {
    final products = await getAllProducts();
    return products.where((p) => p.stock <= p.minStock).toList();
  }

  Future<List<Product>> searchProducts(String query) async {
    final db = await _db.database;
    final data = await db.rawQuery(
      'SELECT * FROM products WHERE name LIKE ? OR barcode LIKE ?',
      ['%$query%', '%$query%'],
    );
    return data.map((e) => Product.fromMap(e)).toList();
  }

  // Category CRUD
  Future<List<Category>> getAllCategories() async {
    final data = await _db.query('categories');
    return data.map((e) => Category.fromMap(e)).toList();
  }

  Future<Category?> getCategoryById(int id) async {
    final data = await _db.queryWhere('categories', 'id = ?', [id]);
    if (data.isNotEmpty) {
      return Category.fromMap(data.first);
    }
    return null;
  }

  Future<int> addCategory(Category category) async {
    return await _db.insert('categories', category.toMap());
  }

  Future<int> updateCategory(Category category) async {
    return await _db.update('categories', category.toMap(), category.id!);
  }

  Future<int> deleteCategory(int id) async {
    // First check if category has products
    final products = await getProductsByCategory(id);
    if (products.isNotEmpty) {
      throw Exception('Cannot delete category with existing products');
    }
    return await _db.delete('categories', id);
  }
}