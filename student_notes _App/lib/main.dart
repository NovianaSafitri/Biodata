import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'home_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // Warna Dasar Dark Neumorphism
  static const Color neumorphismBackground = Color(0xFF2E323E); 
  static const Color accentColor = Color(0xFF4A65E5); // Warna Aksen Biru/Indigo

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Student Notes Dark Pro',
      themeMode: ThemeMode.dark, // Paksa Dark Mode
      
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: neumorphismBackground, 
        cardColor: neumorphismBackground, 
        // Mengatur teks default ke putih
        textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme).apply(
          bodyColor: Colors.white,
          displayColor: Colors.white,
        ),
        // Gaya tombol (FAB)
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: accentColor,
          foregroundColor: Colors.white,
          shape: CircleBorder(),
        ),
        // Mengubah warna highlight input
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: accentColor,
          selectionHandleColor: accentColor,
        ),
        useMaterial3: true,
      ),

      // Tidak ada tema terang, hanya placeholder.
      theme: ThemeData(
        brightness: Brightness.light,
        useMaterial3: true,
      ),

      home: HomePage(toggleTheme: () {}, isDarkMode: true), 
    );
  }
}