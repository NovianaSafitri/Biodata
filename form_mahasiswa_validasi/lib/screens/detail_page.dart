// lib/screens/detail_page.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';

class DetailPage extends StatelessWidget {
  final Map<String, dynamic> data;

  const DetailPage({super.key, required this.data});

  // --- PALET WARNA (SAMA DENGAN FORM) ---
  final Color _bgStart = const Color(0xFF0F2027);
  final Color _bgEnd = const Color(0xFF2C5364);
  final Color _accent = const Color(0xFF00D2FF);
  final Color _glassWhite = const Color(0x1AFFFFFF); // white.withAlpha(26)

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_bgStart, _bgEnd],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // 1. HEADER & ICON SUCCESS
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
                child: Column(
                  children: [
                    ZoomIn(
                      duration: const Duration(milliseconds: 800),
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: _accent.withAlpha(51), // 0.2 opacity
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: _accent.withAlpha(100),
                              blurRadius: 20,
                              spreadRadius: 5,
                            )
                          ],
                        ),
                        child: Icon(Icons.check_rounded, size: 50, color: _accent),
                      ),
                    ),
                    const SizedBox(height: 20),
                    FadeInDown(
                      delay: const Duration(milliseconds: 300),
                      child: Text(
                        "Registrasi Berhasil!",
                        style: GoogleFonts.poppins(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    FadeInDown(
                      delay: const Duration(milliseconds: 500),
                      child: Text(
                        "Data Anda telah tersimpan di sistem.",
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 2. LIST DATA (GLASS CARDS)
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    // Group: Identitas
                    _buildSectionTitle("Identitas Diri", delay: 600),
                    _buildGlassItem("Nama Lengkap", data['name'], Icons.person, delay: 700),
                    _buildGlassItem("Email", data['email'], Icons.email, delay: 800),
                    _buildGlassItem("WhatsApp", data['phone'], Icons.phone, delay: 900),
                    _buildGlassItem("Password", "********", Icons.lock, delay: 1000), // Sensor password

                    const SizedBox(height: 20),

                    // Group: Akademik
                    _buildSectionTitle("Akademik", delay: 1100),
                    Row(
                      children: [
                        Expanded(child: _buildGlassItem("Jurusan", data['jurusan'], Icons.school, delay: 1200)),
                        const SizedBox(width: 10),
                        Expanded(child: _buildGlassItem("Semester", "${data['semester']?.toInt() ?? '-'}", Icons.timeline, delay: 1300)),
                      ],
                    ),
                    _buildGlassItem("Jenis Kelamin", data['gender'], data['gender'] == 'Pria' ? Icons.male : Icons.female, delay: 1400),

                    const SizedBox(height: 20),

                    // Group: Minat
                    _buildSectionTitle("Minat", delay: 1500),
                    _buildHobbiesList(data['hobbies'], delay: 1600),

                    const SizedBox(height: 40),

                    // TOMBOL KEMBALI
                    FadeInUp(
                      delay: const Duration(milliseconds: 1700),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            // Kembali ke halaman awal (Reset) atau tutup
                            Navigator.popUntil(context, (route) => route.isFirst);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _accent,
                            foregroundColor: const Color(0xFF0F2027),
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            elevation: 10,
                            shadowColor: _accent.withAlpha(128),
                          ),
                          child: Text(
                            "TUTUP",
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- WIDGET BUILDER UNTUK ITEM DATA ---

  Widget _buildSectionTitle(String title, {required int delay}) {
    return FadeInLeft(
      delay: Duration(milliseconds: delay),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(
          title,
          style: GoogleFonts.poppins(
            color: _accent,
            fontWeight: FontWeight.w600,
            fontSize: 14,
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildGlassItem(String label, String? value, IconData icon, {required int delay}) {
    return FadeInUp(
      delay: Duration(milliseconds: delay),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _glassWhite,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white.withAlpha(26)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(13),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: _accent, size: 20),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.poppins(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    value ?? '-',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHobbiesList(List<dynamic>? hobbies, {required int delay}) {
    if (hobbies == null || hobbies.isEmpty) return const SizedBox();

    return FadeInUp(
      delay: Duration(milliseconds: delay),
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: hobbies.map((hobi) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: _accent.withAlpha(26),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _accent.withAlpha(77)),
            ),
            child: Text(
              hobi.toString(),
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 14,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}