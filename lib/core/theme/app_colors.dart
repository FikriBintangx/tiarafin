import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

// 1. Definisikan Warna Utama Anda
const Color kBiruPastel = Color(0xFF7DA2FF);
const Color kPutihTransparan = Color.fromRGBO(255, 255, 255, 0.3);
const Color kPutihBorder =
    Color.fromRGBO(255, 255, 255, 0.7); // Border lebih jelas
const Color kTextPrimary = Color(0xFF1E293B); // Teks gelap (bukan hitam murni)
const Color kTextSecondary = Color(0xFF475569); // Teks abu-abu
const Color kScaffoldBackground = Color(0xFFF8F9FE); // Putih sedikit kebiruan

// 2. Buat Gradien Latar Belakang Halaman
final kPageGradient = LinearGradient(
  colors: [
    kBiruPastel.withOpacity(0.2), // Mulai dengan biru pastel tipis
    kScaffoldBackground,
    kScaffoldBackground
  ],
  stops: const [0.0, 0.4, 1.0], // Transisi blur halus di atas
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
);

// 3. Buat Tema Aplikasi
ThemeData getAppTheme() {
  return ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: kScaffoldBackground,
    primaryColor: kBiruPastel,
    fontFamily: GoogleFonts.poppins().fontFamily,

    // Tema AppBar Global (Transparan)
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: GoogleFonts.poppins(
        color: kTextPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
      iconTheme: const IconThemeData(color: kTextPrimary),
      systemOverlayStyle:
          SystemUiOverlayStyle.dark, // Ikon status bar jadi gelap
    ),

    // Tema Teks Global
    textTheme: TextTheme(
      bodyLarge: TextStyle(color: kTextPrimary, fontSize: 16),
      bodyMedium: TextStyle(color: kTextSecondary, fontSize: 14),
      titleLarge: GoogleFonts.poppins(
        color: kTextPrimary,
        fontWeight: FontWeight.w600,
        fontSize: 24,
      ),
      titleMedium: GoogleFonts.poppins(
        color: kTextPrimary,
        fontWeight: FontWeight.w500,
        fontSize: 18,
      ),
      labelLarge: GoogleFonts.poppins(
        color: kTextPrimary,
        fontWeight: FontWeight.w500,
        fontSize: 16,
      ),
    ),
  );
}
