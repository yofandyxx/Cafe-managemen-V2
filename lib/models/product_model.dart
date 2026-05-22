import 'package:flutter/material.dart';

class Product {
  int? id;
  String name;
  int priceBuy;
  int priceSell;
  int stock;
  int minStock;
  int categoryId;
  String image;
  String barcode;
  String description;

  Product({
    this.id,
    required this.name,
    required this.priceBuy,
    required this.priceSell,
    required this.stock,
    required this.minStock,
    required this.categoryId,
    required this.image,
    required this.barcode,
    required this.description,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price_buy': priceBuy,
      'price_sell': priceSell,
      'stock': stock,
      'min_stock': minStock,
      'category_id': categoryId,
      'image': image,
      'barcode': barcode,
      'description': description,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'],
      name: map['name'],
      priceBuy: map['price_buy'],
      priceSell: map['price_sell'],
      stock: map['stock'],
      minStock: map['min_stock'],
      categoryId: map['category_id'],
      image: map['image'] ?? '',
      barcode: map['barcode'] ?? '',
      description: map['description'] ?? '',
    );
  }

  String get stockStatus {
    if (stock <= 0) return 'Habis';
    if (stock <= minStock) return 'Hampir Habis';
    return 'Aman';
  }

  Color get stockColor {
    if (stock <= 0) return Colors.red;
    if (stock <= minStock) return Colors.orange;
    return Colors.green;
  }
}
