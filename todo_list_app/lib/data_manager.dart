// lib/data_manager.dart

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'models/note.dart'; 

class ShoppingDataManager {
  static const _key = 'shopping_list';

  static Future<List<ShoppingItem>> loadItems() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_key);

    if (jsonString == null) {
      return [];
    }

    try {
      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList.map((json) => ShoppingItem.fromJson(json)).toList();
    } catch (e) {
      print('Error loading items: $e');
      return [];
    }
  }

  static Future<void> saveItems(List<ShoppingItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = items.map((item) => item.toJson()).toList();
    final jsonString = json.encode(jsonList);
    await prefs.setString(_key, jsonString);
  }
}