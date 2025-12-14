// lib/main.dart

import 'package:flutter/material.dart';
import 'screens/note_list_screen.dart'; 

void main() {
  runApp(const TodoListApp());
}

class TodoListApp extends StatelessWidget {
  const TodoListApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Shopping List App',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple, 
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.white,
          elevation: 4,
        ),
      ),
      // LANGKAH PENTING: Menghilangkan label DEBUG di pojok kanan atas
      debugShowCheckedModeBanner: false, 
      home: const NoteListScreen(),
    );
  }
}