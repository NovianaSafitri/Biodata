import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'note.dart';
import 'note_form_page.dart';
import 'name_input_page.dart'; 

// =================================================================
//                  CUSTOM PAINTER: TASK GAUGE
// =================================================================

class TaskGaugePainter extends CustomPainter {
  final double taskCount;
  final double totalTasks;
  final Color baseColor;
  final Color progressColor;

  TaskGaugePainter(this.taskCount, this.totalTasks, this.baseColor, this.progressColor);

  @override
  void paint(Canvas canvas, Size size) {
    Paint backgroundPaint = Paint()
      ..color = baseColor.withOpacity(0.3)
      ..strokeWidth = 8.0
      ..style = PaintingStyle.stroke;

    Paint progressPaint = Paint()
      ..color = progressColor
      ..strokeWidth = 8.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    Offset center = Offset(size.width / 2, size.height / 2);
    double radius = size.width / 2;

    canvas.drawCircle(center, radius, backgroundPaint);

    double sweepAngle = (taskCount / totalTasks).clamp(0.0, 1.0) * 2 * 3.14159;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -3.14159 / 2, 
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}

// =================================================================
//                  HOME PAGE WIDGET
// =================================================================

class HomePage extends StatefulWidget {
  final VoidCallback toggleTheme;
  final bool isDarkMode;

  const HomePage({super.key, required this.toggleTheme, required this.isDarkMode});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Note> notes = [];
  List<Note> filteredNotes = [];
  String selectedCategory = 'Semua';
  String selectedFilter = 'Hari ini'; 
  bool isLoading = true;

  // State untuk Nama Pengguna
  String userName = "Pengguna"; 

  final List<String> categories = ['Semua', 'Kuliah', 'Organisasi', 'Pribadi', 'Lain-lain'];
  final List<String> quickFilters = ['Hari ini', 'Mendatang']; 

  // Warna Dark Neumorphism
  static const Color _neumorphismBackground = Color(0xFF2E323E); 
  static const Color _lightShadow = Color(0xFF353945);
  static const Color _darkShadow = Color(0xFF23262A);
  static const Color _accentColor = Color(0xFF4A65E5);
  static const Color _textLight = Colors.white;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  // Fungsi Inisialisasi Utama (Memuat Nama dan Catatan)
  Future<void> _initializeApp() async {
    await _loadUserName();
    await _loadNotes();
    
    if (userName == "Pengguna") {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _promptForName();
      });
    }
  }
  
  // --- PERSISTENCE: LOAD & SAVE USER NAME ---
  Future<void> _loadUserName() async {
    final prefs = await SharedPreferences.getInstance();
    final savedName = prefs.getString('user_name');
    if (savedName != null && savedName.isNotEmpty) {
      setState(() {
        userName = savedName;
      });
    }
  }

  Future<void> _saveUserName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', name);
    setState(() {
      userName = name;
    });
  }
  
  // --- NAVIGASI KE INPUT NAMA ---
  void _promptForName() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const NameInputPage()),
    );
    
    if (result is String && result.isNotEmpty) {
      _saveUserName(result);
    }
  }

  // =================================================================
  //                  HELPER FUNCTIONS (LOGIC & UTILITIES)
  // =================================================================
  
  // --- NEUMORPHISM CONTAINER ---
  // Didefinisikan dan digunakan di sini agar warning "unused_element" hilang
  Widget _buildNeumorphismContainer({
    required Widget child,
    double borderRadius = 15.0,
    double blur = 10.0,
    bool isConcave = false, 
    double depth = 6.0,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        color: _neumorphismBackground,
        boxShadow: isConcave
            ? [
                BoxShadow(
                  color: _darkShadow, offset: Offset(depth / 2, depth / 2),
                  blurRadius: blur, spreadRadius: -1.0,
                ),
                BoxShadow(
                  color: _lightShadow, offset: Offset(-depth / 2, -depth / 2),
                  blurRadius: blur, spreadRadius: -1.0,
                ),
              ]
            : [
                BoxShadow(
                  color: _darkShadow, offset: Offset(depth, depth),
                  blurRadius: blur,
                ),
                BoxShadow(
                  color: _lightShadow, offset: Offset(-depth, -depth),
                  blurRadius: blur,
                ),
              ],
      ),
      child: child,
    );
  }


  // --- PERSISTENCE: LOAD & SAVE NOTES ---
  Future<void> _loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final String? notesJson = prefs.getString('notes');
    if (notesJson != null) {
      final List<dynamic> decodedList = jsonDecode(notesJson);
      setState(() {
        notes = decodedList.map((item) => Note.fromJson(item)).toList();
        _filterNotes();
      });
    }
    setState(() => isLoading = false);
  }

  Future<void> _saveNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedList = jsonEncode(notes.map((note) => note.toJson()).toList());
    await prefs.setString('notes', encodedList);
  }


  // --- FILTER LOGIC ---
  void _setQuickFilter(String filter) {
    setState(() {
      selectedFilter = filter;
      selectedCategory = 'Semua'; 
      _filterNotes();
    });
  }

  void _setCategoryFilter(String category) {
    setState(() {
      selectedCategory = category;
      selectedFilter = ''; 
      _filterNotes();
    });
  }

  void _filterNotes() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    setState(() {
      List<Note> tempFilteredNotes = List.from(notes);

      if (selectedFilter == 'Hari ini') {
        tempFilteredNotes = tempFilteredNotes.where((note) {
          final noteDueDate = DateTime(note.dueDate.year, note.dueDate.month, note.dueDate.day);
          return noteDueDate.isAtSameMomentAs(today);
        }).toList();
      } else if (selectedFilter == 'Cekum dekat') {
        tempFilteredNotes = tempFilteredNotes.where((note) {
          final noteDueDate = DateTime(note.dueDate.year, note.dueDate.month, note.dueDate.day);
          return noteDueDate.isAfter(today); 
        }).toList();
      } else if (selectedFilter == 'Semua') {
      }

      if (selectedCategory != 'Semua') {
        tempFilteredNotes = tempFilteredNotes.where((note) => note.category == selectedCategory).toList();
      }
      
      tempFilteredNotes.sort((a, b) {
        if (a.isCompleted != b.isCompleted) {
          return a.isCompleted ? 1 : -1;
        }
        return a.dueDate.compareTo(b.dueDate);
      });
      
      filteredNotes = tempFilteredNotes;
    });
  }
  
  // --- CRUD (UPDATE/DELETE/NAVIGATION) ---
  void _updateNote(Note updatedNote) {
    final index = notes.indexWhere((n) => n.id == updatedNote.id);
    if (index != -1) {
      setState(() {
        notes[index] = updatedNote;
        _filterNotes();
        _saveNotes();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Catatan berhasil diperbarui!'), duration: Duration(seconds: 1)),
      );
    }
  }

  void _deleteNote(String id) {
    HapticFeedback.heavyImpact(); 
    setState(() {
      notes.removeWhere((note) => note.id == id);
      _filterNotes();
      _saveNotes();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Catatan dihapus'), duration: Duration(seconds: 1)),
    );
  }

  Future<void> _navigateToNoteForm({Note? noteToEdit}) async {
     HapticFeedback.lightImpact();

    final resultNote = await Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (context, animation, secondaryAnimation) => NoteFormPage(noteToEdit: noteToEdit),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeOutCubic;

          final tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
          return SlideTransition(
            position: animation.drive(tween),
            child: child,
          );
        },
      ),
    );

    if (resultNote != null) {
      if (noteToEdit != null) {
        _updateNote(resultNote);
      } else {
        setState(() {
          notes.add(resultNote);
          _filterNotes();
          _saveNotes();
        });
      }
    }
  }
  
  // --- STATUS COMPLETION LOGIC ---
  void _toggleCompletion(Note note) {
    HapticFeedback.lightImpact();

    final updatedNote = note.copyWith(isCompleted: !note.isCompleted);
    final index = notes.indexWhere((n) => n.id == note.id);

    if (index != -1) {
      setState(() {
        notes[index] = updatedNote;
        _filterNotes();
        _saveNotes();
      });

      if (updatedNote.isCompleted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.star, color: Colors.yellowAccent),
                const SizedBox(width: 10),
                Text('Tugas Selesai! Kerja bagus!', style: TextStyle(color: _textLight)),
              ],
            ), 
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2)
          ),
        );
      }
    }
  }

  // --- GAUGE CALCULATION ---
  int get _tasksToday {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return notes.where((note) {
      final noteDueDate = DateTime(note.dueDate.year, note.dueDate.month, note.dueDate.day);
      return noteDueDate.isAtSameMomentAs(today);
    }).length;
  }

  int get _tasksTodayCompleted {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return notes.where((note) {
      final noteDueDate = DateTime(note.dueDate.year, note.dueDate.month, note.dueDate.day);
      return noteDueDate.isAtSameMomentAs(today) && note.isCompleted;
    }).length;
  }

  // --- CATEGORY HELPERS ---
  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Kuliah': return Icons.book;
      case 'Organisasi': return Icons.groups;
      case 'Pribadi': return Icons.home;
      default: return Icons.auto_awesome;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Kuliah': return Colors.blueAccent;
      case 'Organisasi': return Colors.orangeAccent;
      case 'Pribadi': return Colors.greenAccent;
      default: return Colors.purpleAccent;
    }
  }

  // =================================================================
  //                  WIDGETS
  // =================================================================

  // --- WIDGET CHIP FILTER ---
  Widget _buildFilterChip(String label, bool isSelected, {required Function(String) onSelected}) {
    // Styling Dark Neumorphism
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ActionChip(
        label: Text(label),
        labelStyle: TextStyle(
          color: isSelected ? _textLight : Colors.grey[400],
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        backgroundColor: isSelected ? _accentColor.withOpacity(0.5) : _neumorphismBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: BorderSide(
            color: isSelected ? _accentColor : _darkShadow,
            width: 1.5,
          ),
        ),
        onPressed: () => onSelected(label),
        avatar: (label == 'Hari ini') 
                ? Icon(Icons.flash_on, color: isSelected ? _textLight : _accentColor, size: 18) 
                : null,
      ),
    );
  }

  Widget _buildCategoryDropdownChip() {
    // Menggunakan _buildNeumorphismContainer agar Neumorphism tetap konsisten dan menghilangkan warning "unused"
    return _buildNeumorphismContainer( 
      borderRadius: 15,
      depth: 3.0,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selectedCategory != 'Semua' && selectedFilter == '' ? _accentColor.withOpacity(0.1) : _neumorphismBackground,
          borderRadius: BorderRadius.circular(15),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: selectedCategory,
            icon: Icon(Icons.keyboard_arrow_down, color: _accentColor),
            style: TextStyle(color: _accentColor, fontWeight: FontWeight.bold),
            dropdownColor: _neumorphismBackground,
            items: categories.map((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value, style: const TextStyle(color: _textLight)),
              );
            }).toList(),
            onChanged: (newValue) {
              HapticFeedback.lightImpact();
              _setCategoryFilter(newValue!);
            },
          ),
        ),
      ),
    );
  }

  // --- WIDGET NOTE CARD (Dark Neumorphism + Glow) ---
  Widget _buildNoteCard(Note note) {
    Color categoryColor = _getCategoryColor(note.category);
    
    TextDecoration contentDecoration = note.isCompleted ? TextDecoration.lineThrough : TextDecoration.none;
    Color contentColor = note.isCompleted ? Colors.grey.shade600 : _textLight;

    return InkWell(
      onTap: () => _navigateToNoteForm(noteToEdit: note),
      borderRadius: BorderRadius.circular(20), 
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: _neumorphismBackground,
          boxShadow: [
            // Outer Glow (Aksen)
            BoxShadow(
              color: note.isCompleted 
                      ? Colors.grey.withOpacity(0.2) 
                      : categoryColor.withOpacity(0.5), 
              offset: const Offset(0, 5),
              blurRadius: 20,
              spreadRadius: -5,
            ),
          ]
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Kategori dan Tanggal
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Kategori Chip
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: categoryColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(_getCategoryIcon(note.category), size: 18, color: categoryColor),
                      const SizedBox(width: 6),
                      Text(
                        note.category,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: categoryColor),
                      ),
                    ],
                  ),
                ),

                // Tanggal Due Date
                Row(
                  children: [
                    Icon(Icons.calendar_today, size: 12, color: Colors.grey[500]),
                    const SizedBox(width: 4),
                    Text(
                      DateFormat('dd MMM yyyy').format(note.dueDate), 
                      style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 15),
            
            // Judul dan Konten
            Text(
              note.title,
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                fontWeight: FontWeight.w800, 
                color: contentColor,
                decoration: contentDecoration,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              note.content,
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                color: contentColor.withOpacity(0.7),
                decoration: contentDecoration,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: 15),

            // Status Checkbox
            GestureDetector(
              onTap: () => _toggleCompletion(note),
              child: Row(
                children: [
                  Icon(
                    note.isCompleted ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
                    color: note.isCompleted ? Colors.greenAccent : Colors.grey.shade600,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    note.isCompleted ? "Selesai!" : "Tandai Selesai",
                    style: TextStyle(
                      color: note.isCompleted ? Colors.greenAccent : Colors.grey.shade400,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- WIDGET EMPTY STATE ---
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.note_alt_outlined, size: 120, color: _accentColor.withOpacity(0.3)),
          const SizedBox(height: 20),
          Text(
            "Belum ada catatan.",
            style: TextStyle(fontSize: 20, color: Colors.grey[500], fontWeight: FontWeight.bold),
          ),
          Text(
            "Tambahkan tugas baru untuk melihat progres harian Anda!",
            style: TextStyle(fontSize: 16, color: Colors.grey[400]),
          ),
        ],
      ),
    );
  }


  // =================================================================
  //                  BUILD METHOD
  // =================================================================
  @override
  Widget build(BuildContext context) {
    int tasksToday = _tasksToday;
    int remainingTasks = tasksToday - _tasksTodayCompleted;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- CUSTOM HEADER (Integrasi Nama Pengguna + Gauge) ---
            Padding(
              padding: const EdgeInsets.only(top: 20.0, left: 20.0, right: 20.0, bottom: 20.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  
                  // KIRI: Avatar, Salam, dan Judul
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 20, 
                            // Pastikan Anda menambahkan file 'profile.jpg' di folder 'assets'
                            backgroundImage: const AssetImage('assets/images/profil.jpeg'), 
                            backgroundColor: _accentColor,
                          ),
                          const SizedBox(width: 10),
                          // Menggunakan NAMA PENGGUNA
                          Text("Halo, $userName! 👋", 
                            style: TextStyle(fontSize: 18, color: _textLight, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text("Siap produktif hari ini", 
                        style: TextStyle(fontSize: 14, color: Colors.grey[400])),
                      const SizedBox(height: 25),
                      Text("Catatan Tugas", // Judul besar
                          style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                            fontWeight: FontWeight.w800, 
                            fontSize: 28,
                            color: _textLight
                          )
                      ),
                    ],
                  ),

                  // KANAN: Task Gauge (Ukuran 70x70 yang rapi)
                  SizedBox(
                    width: 70, 
                    height: 70, 
                    child: CustomPaint(
                      size: const Size(70, 70), 
                      painter: TaskGaugePainter(
                        _tasksTodayCompleted.toDouble(), 
                        tasksToday.toDouble(), 
                        Colors.grey.shade700, 
                        _accentColor,
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$tasksToday',
                              style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 24,
                                color: remainingTasks > 0 ? _textLight : Colors.greenAccent
                              ),
                            ),
                            Text(
                              'Tugas Hari Ini',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 9, color: Colors.grey[500]),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // --- CHIP FILTER BAR (Horizontal Scroll) ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    // Chip Filter Cepat
                    ...quickFilters.map((filter) => _buildFilterChip(
                        filter, 
                        selectedFilter == filter, 
                        onSelected: _setQuickFilter
                    )),
                    const SizedBox(width: 10),

                    // Chip Semua
                    _buildFilterChip(
                        'Semua', 
                        selectedFilter == 'Semua' && selectedCategory == 'Semua', 
                        onSelected: (label) {
                          _setQuickFilter(label);
                          _setCategoryFilter(label);
                        }
                    ),
                    const SizedBox(width: 10),

                    // Chip Filter Kategori Dropdown
                    _buildCategoryDropdownChip(),
                  ],
                ),
              ),
            ),

            // --- LIST VIEW ---
            Expanded(
              child: isLoading
                  ? Center(child: CircularProgressIndicator(color: _accentColor))
                  : filteredNotes.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: filteredNotes.length,
                          itemBuilder: (context, index) {
                            final note = filteredNotes[index];
                            
                            return AnimatedOpacity(
                              opacity: 1.0, 
                              duration: Duration(milliseconds: 300 + index * 50), 
                              curve: Curves.easeOut,
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 20),
                                child: Dismissible(
                                  key: Key(note.id),
                                  background: Container(
                                    padding: const EdgeInsets.only(right: 20),
                                    decoration: BoxDecoration(color: Colors.red[400], borderRadius: BorderRadius.circular(20)),
                                    alignment: Alignment.centerRight,
                                    child: const Icon(Icons.delete_forever, color: _textLight, size: 35),
                                  ),
                                  direction: DismissDirection.endToStart,
                                  onDismissed: (direction) => _deleteNote(note.id),
                                  child: _buildNoteCard(note),
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
      // FAB (Tombol Tambah)
      floatingActionButton: Padding(
        padding: const EdgeInsets.all(10.0),
        child: FloatingActionButton( 
          heroTag: "addNote",
          onPressed: () => _navigateToNoteForm(),
          child: const Icon(Icons.add, color: _textLight),
          backgroundColor: _accentColor, 
          elevation: 10,
        ),
      ),
    );
  }
}