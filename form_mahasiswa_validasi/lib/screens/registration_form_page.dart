import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart'; // Wajib ada
import 'package:animate_do/animate_do.dart';     // Wajib ada
import '../models/registration_data.dart';
import 'detail_page.dart';

class RegistrationFormPage extends StatefulWidget {
  const RegistrationFormPage({super.key});

  @override
  State<RegistrationFormPage> createState() => _RegistrationFormPageState();
}

class _RegistrationFormPageState extends State<RegistrationFormPage> {
  // --- KUNCI FORM ---
  final List<GlobalKey<FormState>> _formKeys = [
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
  ];

  int _currentStep = 0;
  final RegistrationData _data = RegistrationData();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  final List<String> _jurusanOptions = ['Teknik Informatika', 'Sistem Informasi', 'DKV', 'Manajemen'];
  final List<String> _hobiOptions = ['Membaca', 'Olahraga', 'Coding', 'Traveling', 'Musik'];

  // --- PALET WARNA (Glassmorphism) ---
  final Color _bgStart = const Color(0xFF0F2027); 
  final Color _bgEnd = const Color(0xFF2C5364);   
  final Color _accent = const Color(0xFF00D2FF);  
  final Color _glassWhite = Colors.white.withAlpha(26); // 10% opacity
  final Color _neonRed = const Color(0xFFFF5252);     // Warna Error

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _saveToSharedPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('name', _data.name);
    await prefs.setString('email', _data.email);
    await prefs.setString('phone', _data.phone);
    await prefs.setString('jurusan', _data.jurusan ?? '');
    await prefs.setString('gender', _data.gender ?? '');
    await prefs.setDouble('semester', _data.semester);
    await prefs.setStringList('hobbies', _data.hobbies);
    debugPrint("Data Berhasil Disimpan!");
  }

  void _saveDataFromControllers() {
    _data.name = _nameController.text.trim();
    _data.email = _emailController.text.trim();
    _data.password = _passwordController.text;
    _data.phone = _phoneController.text.trim();
  }

  // --- LOGIKA UTAMA (VALIDASI & NAVIGASI) ---
  void _onStepContinue() async {
    // 1. Simpan teks dari controller ke variabel data
    _saveDataFromControllers();

    // 2. VALIDASI FORM INPUT (Untuk Step 0 & 1)
    // Kita hanya cek validasi Form jika BUKAN di step terakhir
    if (_currentStep < 2) {
      if (_formKeys[_currentStep].currentState != null) {
        if (!_formKeys[_currentStep].currentState!.validate()) {
          return; // Stop jika ada input merah
        }
      }
    }

    // 3. VALIDASI MANUAL STEP 1 (Gender & Jurusan)
    if (_currentStep == 1) {
      if (_data.gender == null) {
        _showCustomSnack('Pilih jenis kelamin dulu ya', isError: true);
        return;
      }
      if (_data.jurusan == null) {
        _showCustomSnack('Jurusan wajib dipilih!', isError: true);
        return;
      }
    }

    // 4. LOGIKA TOMBOL SELESAI (STEP 2)
    if (_currentStep == 2) {
      // Validasi Hobi
      if (_data.hobbies.isEmpty) {
        _showCustomSnack('Pilih hobi minimal satu dong!', isError: true);
        return;
      }
      // Validasi S&K
      if (!_data.agreement) {
        _showCustomSnack('Kamu wajib menyetujui S&K', isError: true);
        return;
      }

      // --- PERBAIKAN DI SINI ---
      try {
        // Tampilkan indikator loading (opsional, tapi bagus untuk UX)
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (c) => const Center(child: CircularProgressIndicator()),
        );

        // Simpan data
        await _saveToSharedPrefs();

        // Tutup loading
        if (!mounted) return; // Cek apakah halaman masih ada
        Navigator.of(context).pop(); 

        // Pindah Halaman
        _submitForm();
        
      } catch (e) {
        // Jika error saat simpan
        if (!mounted) return;
        Navigator.of(context).pop(); // Tutup loading
        _showCustomSnack('Gagal menyimpan data: $e', isError: true);
      }
      return; // Stop di sini, jangan lanjut ke setState bawah
    }

    // 5. PINDAH KE STEP BERIKUTNYA (Jika bukan step terakhir)
    if (_currentStep < 2) {
      setState(() => _currentStep++);
    }
  }

  void _showCustomSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(
        children: [
          Icon(isError ? Icons.warning_amber_rounded : Icons.check_circle, color: Colors.white),
          const SizedBox(width: 10),
          Text(msg, style: GoogleFonts.poppins(color: Colors.white)),
        ],
      ),
      backgroundColor: isError ? _neonRed.withAlpha(204) : _accent,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  void _onStepCancel() {
    if (_currentStep > 0) setState(() => _currentStep--);
  }

  void _submitForm() {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => DetailPage(data: _data.toMap()),
        transitionsBuilder: (_, a, __, c) => FadeTransition(opacity: a, child: c),
      ),
    );
  }

  // --- WIDGET INPUT (NEON ERROR STYLE) ---
  Widget _buildAnimatedInput(TextEditingController ctrl, String label, IconData icon, {bool obscure = false, TextInputType? type}) {
    return Focus(
      child: Builder(
        builder: (context) {
          final bool hasFocus = Focus.of(context).hasFocus;
          return TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 200),
            tween: Tween<double>(begin: 1.0, end: hasFocus ? 1.02 : 1.0),
            builder: (context, scale, child) {
              return Transform.scale(
                scale: scale,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    decoration: BoxDecoration(
                      color: hasFocus ? _accent.withAlpha(26) : _glassWhite,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: hasFocus ? _accent : Colors.white.withAlpha(26),
                        width: hasFocus ? 1.5 : 1,
                      ),
                      boxShadow: hasFocus ? [BoxShadow(color: _accent.withAlpha(77), blurRadius: 12)] : [],
                    ),
                    // Theme Wrapper untuk mematikan warna default
                    child: Theme(
                      data: Theme.of(context).copyWith(
                        colorScheme: ColorScheme.dark(primary: _accent, error: _neonRed),
                      ),
                      child: TextFormField(
                        controller: ctrl,
                        obscureText: obscure,
                        keyboardType: type,
                        style: GoogleFonts.poppins(color: Colors.white),
                        cursorColor: _accent,
                        decoration: InputDecoration(
                          labelText: label,
                          labelStyle: GoogleFonts.poppins(color: hasFocus ? _accent : Colors.grey[400]),
                          prefixIcon: Icon(icon, color: hasFocus ? _accent : Colors.grey[400]),
                          
                          // Style Error Kustom (Tanpa Garis Bawah)
                          errorStyle: GoogleFonts.poppins(color: _neonRed, fontWeight: FontWeight.bold, fontSize: 12),
                          errorBorder: InputBorder.none,
                          focusedErrorBorder: InputBorder.none,
                          
                          // Border default dimatikan
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                        ),
                        validator: (v) => (v == null || v.isEmpty) ? 'Kolom ini wajib diisi' : null,
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        }
      ),
    );
  }

  // --- WIDGET GENDER ---
  Widget _buildGenderCard(String label, IconData icon, bool isSelected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutBack,
          padding: const EdgeInsets.symmetric(vertical: 20),
          margin: const EdgeInsets.symmetric(horizontal: 5),
          decoration: BoxDecoration(
            color: isSelected ? _accent : _glassWhite,
            borderRadius: BorderRadius.circular(20),
            boxShadow: isSelected ? [BoxShadow(color: _accent.withAlpha(128), blurRadius: 15, offset: const Offset(0, 5))] : [],
          ),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? Colors.black87 : Colors.white, size: 30),
              const SizedBox(height: 8),
              Text(label, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: isSelected ? Colors.black87 : Colors.white)),
            ],
          ),
        ),
      ),
    );
  }

  // --- WIDGET TOMBOL ---
  Widget _buildActionButton(String text, VoidCallback onTap, {bool isPrimary = true}) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque, // Agar seluruh area tombol bisa diklik
        child: TweenAnimationBuilder<double>(
          duration: const Duration(milliseconds: 100),
          tween: Tween(begin: 1.0, end: 1.0),
          builder: (context, scale, child) {
            return Container(
              padding: const EdgeInsets.symmetric(vertical: 18),
              decoration: BoxDecoration(
                gradient: isPrimary ? LinearGradient(colors: [_accent, const Color(0xFF3A7BD5)]) : null,
                color: isPrimary ? null : Colors.transparent,
                borderRadius: BorderRadius.circular(15),
                border: isPrimary ? null : Border.all(color: Colors.white24),
                boxShadow: isPrimary ? [BoxShadow(color: _accent.withAlpha(102), blurRadius: 15, offset: const Offset(0, 5))] : [],
              ),
              child: Center(
                child: Text(text, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: isPrimary ? Colors.black87 : Colors.white, letterSpacing: 1)),
              ),
            );
          },
        ),
      ),
    );
  }

  // --- STEPPER STEPS ---
  List<Step> _buildSteps() {
    return [
      // STEP 1: Identitas
      Step(
        title: const SizedBox.shrink(),
        isActive: _currentStep >= 0,
        state: StepState.indexed,
        content: Form(
          key: _formKeys[0],
          child: FadeInRight(
            duration: const Duration(milliseconds: 500),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Identitas", style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                Text("Mari berkenalan lebih dekat.", style: GoogleFonts.poppins(fontSize: 14, color: Colors.white54)),
                const SizedBox(height: 30),
                _buildAnimatedInput(_nameController, "Nama Lengkap", Icons.person_outline),
                _buildAnimatedInput(_emailController, "Alamat Email", Icons.email_outlined),
                _buildAnimatedInput(_passwordController, "Password", Icons.lock_outline, obscure: true),
                _buildAnimatedInput(_phoneController, "WhatsApp", Icons.phone_outlined, type: TextInputType.phone),
              ],
            ),
          ),
        ),
      ),

      // STEP 2: Akademik
      Step(
        title: const SizedBox.shrink(),
        isActive: _currentStep >= 1,
        state: StepState.indexed,
        content: Form(
          key: _formKeys[1],
          child: FadeInUp(
            duration: const Duration(milliseconds: 500),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Akademik", style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                Text("Status perkuliahan Anda.", style: GoogleFonts.poppins(fontSize: 14, color: Colors.white54)),
                const SizedBox(height: 30),
                Row(
                  children: [
                    _buildGenderCard('Pria', Icons.male, _data.gender == 'Pria', () => setState(() => _data.gender = 'Pria')),
                    _buildGenderCard('Wanita', Icons.female, _data.gender == 'Wanita', () => setState(() => _data.gender = 'Wanita')),
                  ],
                ),
                const SizedBox(height: 25),
                // Dropdown Jurusan
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                  decoration: BoxDecoration(color: _glassWhite, borderRadius: BorderRadius.circular(15)),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      dropdownColor: const Color(0xFF1F2833),
                      value: _data.jurusan,
                      hint: Text("Pilih Jurusan", style: GoogleFonts.poppins(color: Colors.grey)),
                      style: GoogleFonts.poppins(color: Colors.white),
                      icon: Icon(Icons.keyboard_arrow_down, color: _accent),
                      isExpanded: true,
                      items: _jurusanOptions.map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
                      onChanged: (v) => setState(() => _data.jurusan = v),
                    ),
                  ),
                ),
                const SizedBox(height: 25),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                   Text("Semester", style: GoogleFonts.poppins(color: Colors.white70)),
                   Text("${_data.semester.toInt()}", style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold, color: _accent)),
                ]),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: _accent,
                    inactiveTrackColor: Colors.white10,
                    thumbColor: Colors.white,
                    overlayColor: _accent.withAlpha(51),
                  ),
                  child: Slider(
                    value: _data.semester, min: 1, max: 8, divisions: 7,
                    onChanged: (v) => setState(() => _data.semester = v),
                  ),
                )
              ],
            ),
          ),
        ),
      ),

      // STEP 3: Minat (Tanpa Form Widget)
      Step(
        title: const SizedBox.shrink(),
        isActive: _currentStep >= 2,
        state: StepState.indexed,
        content: FadeIn(
          duration: const Duration(milliseconds: 600),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Minat & Syarat", style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
              const SizedBox(height: 20),
              Wrap(
                spacing: 10, runSpacing: 10,
                children: _hobiOptions.map((h) {
                  final selected = _data.hobbies.contains(h);
                  return FilterChip(
                    label: Text(h),
                    selected: selected,
                    onSelected: (v) => setState(() => v ? _data.hobbies.add(h) : _data.hobbies.remove(h)),
                    backgroundColor: Colors.transparent,
                    selectedColor: _accent,
                    checkmarkColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: selected ? _accent : Colors.white24)),
                    labelStyle: GoogleFonts.poppins(color: selected ? Colors.black87 : Colors.white),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  );
                }).toList(),
              ),
              const SizedBox(height: 30),
              Container(
                decoration: BoxDecoration(color: _glassWhite, borderRadius: BorderRadius.circular(15), border: _data.agreement ? Border.all(color: _accent) : null),
                child: SwitchListTile(
                  title: Text("Saya setuju dengan S&K", style: GoogleFonts.poppins(color: Colors.white)),
                  value: _data.agreement,
                  activeThumbColor: _accent,
                  onChanged: (v) => setState(() => _data.agreement = v),
                ),
              ),
            ],
          ),
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: const ColorScheme.dark().copyWith(primary: _accent, onSurface: Colors.white),
        canvasColor: Colors.transparent,
        shadowColor: Colors.transparent,
      ),
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [_bgStart, _bgEnd]),
          ),
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Row(
                    children: [
                       ...List.generate(3, (index) => AnimatedContainer(
                         duration: const Duration(milliseconds: 300),
                         margin: const EdgeInsets.only(right: 8),
                         width: _currentStep == index ? 30 : 10,
                         height: 10,
                         decoration: BoxDecoration(
                           color: _currentStep >= index ? _accent : Colors.white12,
                           borderRadius: BorderRadius.circular(5),
                           boxShadow: _currentStep == index ? [BoxShadow(color: _accent.withAlpha(128), blurRadius: 10)] : []
                         ),
                       )),
                    ],
                  ),
                ),
                
                Expanded(
                  child: Stepper(
                    type: StepperType.horizontal,
                    physics: const BouncingScrollPhysics(),
                    elevation: 0,
                    currentStep: _currentStep,
                    onStepContinue: _onStepContinue, 
                    onStepCancel: _onStepCancel,
                    onStepTapped: (step) {
                       if (step < _currentStep || (_currentStep < 2 && _formKeys[_currentStep].currentState!.validate())) {
                         setState(() => _currentStep = step);
                       }
                    },
                    controlsBuilder: (context, details) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 40.0),
                        child: Row(
                          children: [
                            if (_currentStep > 0) ...[
                              _buildActionButton("KEMBALI", _onStepCancel, isPrimary: false),
                              const SizedBox(width: 15),
                            ],
                            _buildActionButton(_currentStep == 2 ? "SELESAI" : "LANJUT", _onStepContinue),
                          ],
                        ),
                      );
                    },
                    steps: _buildSteps().map((s) => Step(title: const SizedBox.shrink(), label: null, isActive: s.isActive, state: s.state, content: s.content)).toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}