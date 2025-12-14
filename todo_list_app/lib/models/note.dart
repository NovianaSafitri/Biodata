// lib/models/note.dart

import 'dart:convert';

// Enum untuk Kategori
enum Category {
  makanan,
  minuman,
  elektronik,
  lainnya,
}

// Map untuk mengubah enum ke String yang lebih mudah dibaca
const Map<Category, String> categoryNames = {
  Category.makanan: 'Makanan',
  Category.minuman: 'Minuman',
  Category.elektronik: 'Elektronik',
  Category.lainnya: 'Lainnya',
};

class ShoppingItem {
  String id;
  String name;
  int quantity;
  Category category;
  bool isPurchased;

  ShoppingItem({
    required this.id,
    required this.name,
    this.quantity = 1,
    this.category = Category.lainnya,
    this.isPurchased = false,
  });

  factory ShoppingItem.fromJson(Map<String, dynamic> json) {
    return ShoppingItem(
      id: json['id'],
      name: json['name'],
      quantity: json['quantity'],
      category: Category.values.firstWhere(
        (e) => e.toString() == 'Category.${json['category']}',
        orElse: () => Category.lainnya,
      ),
      isPurchased: json['isPurchased'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'quantity': quantity,
      'category': category.toString().split('.').last,
      'isPurchased': isPurchased,
    };
  }
}