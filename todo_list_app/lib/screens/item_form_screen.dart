// lib/screens/item_form_screen.dart (STABIL)

import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
// Hapus import yang bermasalah
import '../models/note.dart'; 

class ItemFormScreen extends StatefulWidget {
  final ShoppingItem? itemToEdit;
  const ItemFormScreen({super.key, this.itemToEdit});

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _name;
  late int _quantity;
  late Category _selectedCategory;

  @override
  void initState() {
    super.initState();
    _name = widget.itemToEdit?.name ?? '';
    _quantity = widget.itemToEdit?.quantity ?? 1;
    _selectedCategory = widget.itemToEdit?.category ?? Category.makanan;
  }

  void _saveForm() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      
      // Haptic Feedback Dihapus
      
      final resultItem = ShoppingItem(
        id: widget.itemToEdit?.id ?? const Uuid().v4(),
        name: _name,
        quantity: _quantity,
        category: _selectedCategory,
        isPurchased: widget.itemToEdit?.isPurchased ?? false,
      );
      
      Navigator.of(context).pop(resultItem);
    }
  }

  @override
  Widget build(BuildContext context) {
    final heroTag = widget.itemToEdit != null ? 'itemTitle-${widget.itemToEdit!.id}' : 'newItemTitle';

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.itemToEdit == null ? 'Tambah Item Baru' : 'Edit Item'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check_circle_outline), 
            onPressed: _saveForm
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Hero( 
                tag: heroTag,
                child: Material(
                  color: Colors.transparent,
                  child: Text(
                    widget.itemToEdit?.name ?? 'Nama Item',
                    style: TextStyle(
                      fontSize: 28, 
                      fontWeight: FontWeight.bold, 
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                ),
              ),
              const Divider(height: 30),
              
              TextFormField(
                initialValue: _name,
                decoration: const InputDecoration(
                  labelText: 'Nama Item',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.label),
                ),
                validator: (value) => value!.trim().isEmpty ? 'Nama tidak boleh kosong.' : null,
                onSaved: (value) => _name = value!,
              ),
              const SizedBox(height: 15),
              
              TextFormField(
                initialValue: _quantity.toString(),
                decoration: const InputDecoration(
                  labelText: 'Jumlah',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.numbers),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (int.tryParse(value!) == null || int.tryParse(value!)! <= 0) {
                    return 'Masukkan jumlah yang valid.';
                  }
                  return null;
                },
                onSaved: (value) => _quantity = int.parse(value!),
              ),
              const SizedBox(height: 25),
              
              DropdownButtonFormField<Category>(
                value: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Kategori Item',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                items: Category.values.map((Category cat) {
                  return DropdownMenuItem<Category>(
                    value: cat,
                    child: Text(categoryNames[cat]!),
                  );
                }).toList(),
                onChanged: (Category? newValue) {
                  setState(() {
                    _selectedCategory = newValue!;
                  });
                },
                onSaved: (newValue) => _selectedCategory = newValue!,
              ),
              const SizedBox(height: 40),
              
              ElevatedButton.icon(
                onPressed: _saveForm,
                icon: Icon(widget.itemToEdit == null ? Icons.save : Icons.update),
                label: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  child: Text(
                    widget.itemToEdit == null ? 'SIMPAN ITEM' : 'PERBARUI',
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  elevation: 5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}