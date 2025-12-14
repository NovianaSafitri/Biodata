// lib/screens/note_list_screen.dart (STABIL & Cantik)

import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/note.dart';
import '../data_manager.dart';
import 'item_form_screen.dart'; 


// Helper untuk Warna Otomatis Berdasarkan Kategori
Color _getCategoryColor(Category category) {
  switch (category) {
    case Category.makanan:
      return Colors.green.shade600;
    case Category.minuman:
      return Colors.blue.shade600;
    case Category.elektronik:
      return Colors.red.shade600;
    case Category.lainnya:
      return Colors.purple.shade600;
  }
}

class NoteListScreen extends StatefulWidget {
  const NoteListScreen({super.key});

  @override
  State<NoteListScreen> createState() => _NoteListScreenState();
}

class _NoteListScreenState extends State<NoteListScreen> with SingleTickerProviderStateMixin {
  List<ShoppingItem> _shoppingList = [];
  Category? _selectedFilter;
  
  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  void _loadItems() async {
    final loadedItems = await ShoppingDataManager.loadItems();
    setState(() {
      _shoppingList = loadedItems;
    });
  }

  void _saveItems() {
    ShoppingDataManager.saveItems(_shoppingList);
  }

  void _togglePurchaseStatus(ShoppingItem item) {
    // Tanpa Haptic Feedback
    setState(() {
      item.isPurchased = !item.isPurchased;
      _saveItems();
    });
  }

  void _removeItem(String id) {
    setState(() {
      _shoppingList.removeWhere((item) => item.id == id);
      _saveItems();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Item dihapus.'), duration: Duration(seconds: 1)),
    );
  }

  void _showItemForm([ShoppingItem? itemToEdit]) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => ItemFormScreen(itemToEdit: itemToEdit),
      ),
    );

    if (result != null && result is ShoppingItem) {
      setState(() {
        if (itemToEdit == null) {
          _shoppingList.add(result);
        } else {
          final index = _shoppingList.indexWhere((item) => item.id == result.id);
          if (index != -1) {
            _shoppingList[index] = result;
          }
        }
        _saveItems();
      });
    }
  }
  
  @override
  Widget build(BuildContext context) {
    final filteredList = _shoppingList.where((item) {
      if (_selectedFilter == null) return true;
      return item.category == _selectedFilter;
    }).toList();
    
    final purchased = filteredList.where((item) => item.isPurchased).toList();
    final remaining = filteredList.where((item) => !item.isPurchased).toList();
    
    final purchasedCount = purchased.length;
    final remainingCount = remaining.length;


    return Scaffold(
      appBar: AppBar(
        title: const Text('🛒 Shopping List Pro Max'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          _buildFilterDropdown(),
        ],
      ),
      body: Column(
        children: [
          // 1. Dashboard Total Item (Gradients dan Animasi Bawaan)
          _buildTotalDashboard(purchasedCount, remainingCount),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              children: [
                _buildSectionHeader('🔥 BELUM DIBELI', Colors.deepPurple),
                // Daftar Item Belum Dibeli
                if (remaining.isEmpty) _buildEmptyState('Tidak ada item yang perlu dibeli.'),
                ...remaining.map((item) => _buildShoppingItemCard(item, false)).toList(),
                
                const SizedBox(height: 20),

                _buildSectionHeader('✅ SUDAH DIBELI', Colors.green),
                // Daftar Item Sudah Dibeli
                if (purchased.isEmpty) _buildEmptyState('Semua item telah dibeli!'),
                ...purchased.map((item) => _buildShoppingItemCard(item, true)).toList(),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showItemForm(),
        icon: const Icon(Icons.add_shopping_cart),
        label: const Text('Tambah Item'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  // --- Widget Kustom ---

  // Dashboard Total Item (Menggunakan Gradient Bawaan)
  Widget _buildTotalDashboard(int purchasedCount, int remainingCount) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      color: Colors.grey.shade100, // Latar terang
      child: Row(
        children: [
          Expanded(child: _buildStatCard('Pending', remainingCount, const Color(0xFF7B1FA2), const Color(0xFF9C27B0))),
          const SizedBox(width: 15),
          Expanded(child: _buildStatCard('Purchased', purchasedCount, Colors.green.shade600, Colors.teal)),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, int count, Color color1, Color color2) {
    return AnimatedContainer( // Animasi Bawaan
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        gradient: LinearGradient(
          colors: [color1, color2],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: color1.withOpacity(0.5),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 5),
          AnimatedSwitcher( // Animasi Pergantian Angka Bawaan
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (Widget child, Animation<double> animation) {
              return ScaleTransition(scale: animation, child: child);
            },
            child: Text(
              '$count',
              key: ValueKey<int>(count), 
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildSectionHeader(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(title.contains('BELUM') ? Icons.local_fire_department : Icons.check_circle, color: color),
          const SizedBox(width: 8),
          Text(title, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: color)),
          const Expanded(child: Divider(indent: 10)),
        ],
      ),
    );
  }


  // Card Item Belanja dengan Color Coding
  Widget _buildShoppingItemCard(ShoppingItem item, bool isPurchased) {
    final categoryColor = _getCategoryColor(item.category);
    
    return Card(
      elevation: isPurchased ? 1 : 4,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: isPurchased ? categoryColor.withOpacity(0.05) : Colors.white,
      child: AnimatedContainer( // Animasi Bawaan untuk transisi status
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border(
            left: BorderSide(color: isPurchased ? categoryColor : Colors.deepPurple, width: 5),
          ),
        ),
        child: ListTile(
          onTap: () => _togglePurchaseStatus(item),
          leading: Icon(
            isPurchased ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
            color: isPurchased ? categoryColor : Colors.deepPurple,
            size: 30,
          ),
          title: Hero( 
            tag: 'itemTitle-${item.id}',
            child: Text(
              '${item.name} (x${item.quantity})',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                decoration: isPurchased ? TextDecoration.lineThrough : TextDecoration.none,
                color: isPurchased ? Colors.grey.shade600 : Colors.black87,
              ),
            ),
          ),
          subtitle: Text(
            'Kategori: ${categoryNames[item.category]}',
            style: TextStyle(color: categoryColor),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(Icons.edit, color: Colors.blueGrey, size: 20),
                onPressed: () => _showItemForm(item),
              ),
              IconButton(
                icon: const Icon(Icons.delete_forever, color: Colors.red, size: 20),
                onPressed: () => _removeItem(item.id),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterDropdown() {
    return PopupMenuButton<Category?>(
      icon: const Icon(Icons.filter_list),
      onSelected: (Category? newValue) {
        setState(() {
          _selectedFilter = newValue;
        });
      },
      itemBuilder: (BuildContext context) {
        return <PopupMenuEntry<Category?>>[
          const PopupMenuItem<Category?>(
            value: null,
            child: Text('Tampilkan Semua'),
          ),
          const PopupMenuDivider(),
          ...Category.values.map((Category cat) {
            return PopupMenuItem<Category>(
              value: cat,
              child: Text(categoryNames[cat]!),
            );
          }).toList(),
        ];
      },
    );
  }
  
  Widget _buildEmptyState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          children: [
            Icon(Icons.inbox_outlined, size: 60, color: Colors.grey.shade400),
            const SizedBox(height: 10),
            Text(
              message,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}