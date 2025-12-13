import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart'; // Untuk format tanggal
import 'note.dart';

class NoteFormPage extends StatefulWidget {
  final Note? noteToEdit; 

  const NoteFormPage({super.key, this.noteToEdit});

  @override
  State<NoteFormPage> createState() => _NoteFormPageState();
}

class _NoteFormPageState extends State<NoteFormPage> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  
  String _selectedCategory = 'Kuliah';
  DateTime _selectedDate = DateTime.now(); // State untuk Due Date
  
  final List<String> _categories = ['Kuliah', 'Organisasi', 'Pribadi', 'Lain-lain'];

  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;

  // Warna Neumorphism
  static const Color _neumorphismBackground = Color(0xFF2E323E);
  static const Color _lightShadow = Color(0xFF353945);
  static const Color _darkShadow = Color(0xFF23262A);

  bool get isEditing => widget.noteToEdit != null;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.5), 
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));
    _animationController.forward(); 

    if (isEditing) {
      _titleController.text = widget.noteToEdit!.title;
      _contentController.text = widget.noteToEdit!.content;
      _selectedCategory = widget.noteToEdit!.category;
      _selectedDate = widget.noteToEdit!.dueDate; // Ambil Due Date yang sudah ada
    } else {
       // Atur Due Date default 1 hari setelah hari ini jika mode tambah
      _selectedDate = DateTime.now().add(const Duration(days: 1)); 
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _animationController.dispose();
    super.dispose();
  }
  
  // --- FUNGSI PICKER TANGGAL ---
  Future<void> _selectDate(BuildContext context) async {
    HapticFeedback.lightImpact();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(), // Tugas tidak bisa ditetapkan di masa lalu
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith( // Tema DatePicker Dark/Aksen
            colorScheme: const ColorScheme.dark(
              primary: Colors.indigoAccent,
              onPrimary: Colors.white,
              surface: _neumorphismBackground,
              onSurface: Colors.white70,
            ),
            dialogBackgroundColor: _neumorphismBackground,
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _saveNote() {
    if (_formKey.currentState!.validate()) {
      final Note resultNote;

      if (isEditing) {
        resultNote = widget.noteToEdit!.copyWith(
          title: _titleController.text,
          content: _contentController.text,
          category: _selectedCategory,
          dueDate: _selectedDate, // Simpan Due Date baru
        );
      } else {
        resultNote = Note(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: _titleController.text,
          content: _contentController.text,
          category: _selectedCategory,
          createdAt: DateTime.now(),
          dueDate: _selectedDate, // Simpan Due Date
        );
      }

      Navigator.pop(context, resultNote);
    }
  }

  Widget _buildNeumorphismContainer({
    required Widget child,
    double borderRadius = 15.0,
    bool isConcave = false,
  }) {
    return Container(
      padding: isConcave ? const EdgeInsets.all(4) : EdgeInsets.zero,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        color: _neumorphismBackground,
        boxShadow: isConcave
            ? [
                BoxShadow(color: _darkShadow, offset: const Offset(3, 3), blurRadius: 6, spreadRadius: -1.0),
                BoxShadow(color: _lightShadow, offset: const Offset(-3, -3), blurRadius: 6, spreadRadius: -1.0),
              ]
            : [
                BoxShadow(color: _darkShadow, offset: const Offset(4, 4), blurRadius: 8),
                BoxShadow(color: _lightShadow, offset: const Offset(-4, -4), blurRadius: 8),
              ],
      ),
      child: child,
    );
  }

  // ... (Widget _getIconForCategory tetap sama)
  Widget _getIconForCategory(String cat) {
    switch (cat) {
      case 'Kuliah': return const Icon(Icons.book, color: Colors.blueAccent, size: 20);
      case 'Organisasi': return const Icon(Icons.groups, color: Colors.orangeAccent, size: 20);
      case 'Pribadi': return const Icon(Icons.home, color: Colors.greenAccent, size: 20);
      default: return const Icon(Icons.auto_awesome, color: Colors.purpleAccent, size: 20);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? "Edit Catatan" : "Tambah Catatan Baru"),
        elevation: 0,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Input Kategori (Neumorphism Cekung) ---
              SlideTransition(
                position: _slideAnimation,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Kategori Tugas", style: TextStyle(color: Colors.grey[400], fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    _buildNeumorphismContainer(
                      borderRadius: 15,
                      isConcave: true, 
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedCategory,
                            isExpanded: true,
                            dropdownColor: _neumorphismBackground,
                            items: _categories.map((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Row(
                                  children: [
                                    _getIconForCategory(value),
                                    const SizedBox(width: 10),
                                    Text(value, style: const TextStyle(color: Colors.white70)),
                                  ],
                                ),
                              );
                            }).toList(),
                            onChanged: (newValue) {
                              HapticFeedback.lightImpact(); 
                              setState(() {
                                _selectedCategory = newValue!;
                              });
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
              
              // --- Input Due Date (Pemilih Tanggal Baru) ---
              SlideTransition(
                position: _slideAnimation,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Jatuh Tempo Tugas", style: TextStyle(color: Colors.grey[400], fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: () => _selectDate(context),
                      child: _buildNeumorphismContainer(
                        borderRadius: 15,
                        isConcave: true,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                DateFormat('EEEE, dd MMM yyyy').format(_selectedDate),
                                style: const TextStyle(fontSize: 16, color: Colors.white),
                              ),
                              const Icon(Icons.calendar_today, color: Colors.indigoAccent),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),

              // --- Input Judul ---
              SlideTransition(
                position: _slideAnimation,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: TextFormField(
                    controller: _titleController,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Judul Tugas...",
                      hintStyle: TextStyle(color: Colors.grey[600]),
                      filled: true,
                      fillColor: _neumorphismBackground,
                      border: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey.shade700, width: 2),
                      ),
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey.shade700, width: 2),
                      ),
                      focusedBorder: const UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.indigoAccent, width: 3),
                      ),
                      prefixIcon: const Icon(Icons.title, color: Colors.indigoAccent),
                    ),
                    validator: (value) => value!.isEmpty ? 'Judul tidak boleh kosong' : null,
                  ),
                ),
              ),

              // --- Input Deskripsi ---
              SlideTransition(
                position: _slideAnimation,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 30),
                  child: TextFormField(
                    controller: _contentController,
                    maxLines: 6,
                    style: const TextStyle(color: Colors.white70),
                    decoration: InputDecoration(
                      hintText: "Detail tugas atau catatan...",
                      hintStyle: TextStyle(color: Colors.grey[600]),
                      filled: true,
                      fillColor: _neumorphismBackground,
                      border: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey.shade700, width: 2),
                      ),
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey.shade700, width: 2),
                      ),
                      focusedBorder: const UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.indigoAccent, width: 3),
                      ),
                      alignLabelWithHint: true,
                    ),
                    validator: (value) => value!.isEmpty ? 'Isi catatan tidak boleh kosong' : null,
                  ),
                ),
              ),
              
              // --- Tombol Simpan/Update ---
              SlideTransition(
                position: _slideAnimation,
                child: SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _saveNote,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isEditing ? Colors.green : Colors.indigoAccent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      elevation: 8,
                      shadowColor: isEditing ? Colors.green.withOpacity(0.5) : Colors.indigo.withOpacity(0.5),
                    ),
                    child: Text(
                      isEditing ? "Update Catatan" : "Simpan Catatan", 
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)
                    ),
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