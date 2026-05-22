import 'package:flutter/material.dart';
import 'package:scms_pro/core/database/database_helper.dart';
import 'package:scms_pro/models/category_model.dart';

class CategoryProvider extends ChangeNotifier {
  List<Category> _categories = [];

  List<Category> get categories => _categories;

  Future<void> loadCategories() async {
    final db = DatabaseHelper();
    final data = await db.query('categories');
    _categories = data.map((e) => Category.fromMap(e)).toList();
    notifyListeners();
  }

  Future<void> addCategory(Category category) async {
    final db = DatabaseHelper();
    await db.insert('categories', category.toMap());
    await loadCategories();
  }

  Future<void> updateCategory(Category category) async {
    final db = DatabaseHelper();
    await db.update('categories', category.toMap(), category.id!);
    await loadCategories();
  }

  Future<void> deleteCategory(int id) async {
    final db = DatabaseHelper();
    await db.delete('categories', id);
    await loadCategories();
  }

  Category? getCategoryById(int id) {
    try {
      return _categories.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }
}