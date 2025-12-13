import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class NameInputPage extends StatefulWidget {
  const NameInputPage({super.key});

  @override
  State<NameInputPage> createState() => _NameInputPageState();
}

class _NameInputPageState extends State<NameInputPage> {
  final _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  // Warna Tema (Diambil dari Dark Theme agar konsisten)
  static const Color accentColor = Color(0xFF4A65E5);
  static const Color neumorphismBackground = Color(0xFF2E323E);
  static const Color textLight = Colors.white;

  void _saveName() {
    if (_formKey.currentState!.validate()) {
      HapticFeedback.lightImpact();
      // Mengirimkan nama kembali ke HomePage
      Navigator.pop(context, _nameController.text); 
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: neumorphismBackground,
      appBar: AppBar(
        title: const Text("Selamat Datang!"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(30),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.person_pin, size: 80, color: accentColor),
              const SizedBox(height: 20),
              Text(
                "Mari kita mulai. Siapa nama Anda?",
                style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                  fontWeight: FontWeight.bold,
                  color: textLight,
                ),
              ),
              const SizedBox(height: 30),
              
              // Input Nama
              TextFormField(
                controller: _nameController,
                style: const TextStyle(color: textLight),
                decoration: InputDecoration(
                  labelText: "Nama Panggilan Anda",
                  labelStyle: TextStyle(color: textLight.withOpacity(0.7)),
                  hintText: "Contoh: Safitri",
                  prefixIcon: const Icon(Icons.person, color: accentColor),
                  filled: true,
                  fillColor: neumorphismBackground,
                  
                  // Styling Dark/Neumorphism
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide(color: Colors.grey.shade700),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide(color: Colors.grey.shade700),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(color: accentColor, width: 2),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nama tidak boleh kosong.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 40),
              
              // Tombol Simpan
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _saveName,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    elevation: 5,
                  ),
                  child: const Text(
                    "Mulai Sekarang", 
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}