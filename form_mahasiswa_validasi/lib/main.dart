// lib/main.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // Pastikan import ini ada
import 'screens/registration_form_page.dart';

void main() {
  runApp(const FormMahasiswaValidasi());
}

class FormMahasiswaValidasi extends StatelessWidget {
  const FormMahasiswaValidasi({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Form Mahasiswa High-End',
      debugShowCheckedModeBanner: false,
      
      // --- TEMA GLOBAL (SINKRONISASI) ---
      theme: ThemeData(
        brightness: Brightness.dark,
        
        // Background disamakan dengan warna awal Gradient (#0F2027)
        // Agar tidak ada flash putih/hitam saat transisi
        scaffoldBackgroundColor: const Color(0xFF0F2027),
        
        // Font Global: Poppins
        textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
        
        // Skema Warna Neon Cyan
        colorScheme: const ColorScheme.dark().copyWith(
          primary: const Color(0xFF00D2FF), // Neon Cyan
          secondary: const Color(0xFF00D2FF),
          surface: const Color(0xFF1E293B), // Warna Card
        ),
        
        // Transisi Halaman Default (Zoom/Fade)
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: ZoomPageTransitionsBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          },
        ),
        
        useMaterial3: true,
      ),
      
      home: const RegistrationFormPage(),
    );
  }
}