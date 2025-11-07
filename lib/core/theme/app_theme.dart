import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// 🎨 WARNA UTAMA
const Color kBiruPastel = Color(0xFF7DA2FF);
const Color kPutihTransparan = Color.fromRGBO(255, 255, 255, 0.3);
const Color kPutihBorder = Color.fromRGBO(255, 255, 255, 0.7);
const Color kTextPrimary = Color(0xFF1E293B);
const Color kTextSecondary = Color(0xFF475569);
const Color kScaffoldBackground = Color(0xFFF8F9FE);

/// 🌈 GRADIENT HALAMAN UTAMA
final kPageGradient = LinearGradient(
  colors: [
    kBiruPastel.withOpacity(0.2),
    kScaffoldBackground,
    kScaffoldBackground,
  ],
  stops: const [0.0, 0.4, 1.0],
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
);

/// 🌞 --- LIGHT THEME (Default) ---
ThemeData getAppTheme() {
  return ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: kScaffoldBackground,
    primaryColor: kBiruPastel,
    fontFamily: GoogleFonts.poppins().fontFamily,

    // Tema AppBar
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
      systemOverlayStyle: SystemUiOverlayStyle.dark,
    ),

    // Tema teks global
    textTheme: TextTheme(
      bodyLarge: GoogleFonts.poppins(
          color: kTextPrimary, fontSize: 16, fontWeight: FontWeight.w400),
      bodyMedium: GoogleFonts.poppins(
          color: kTextSecondary, fontSize: 14, fontWeight: FontWeight.w400),
      titleLarge: GoogleFonts.poppins(
          color: kTextPrimary, fontWeight: FontWeight.w600, fontSize: 24),
      titleMedium: GoogleFonts.poppins(
          color: kTextPrimary, fontWeight: FontWeight.w500, fontSize: 18),
      labelLarge: GoogleFonts.poppins(
          color: kTextPrimary, fontWeight: FontWeight.w500, fontSize: 16),
    ),

    // Button
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: kBiruPastel,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );
}

/// 🌙 --- DARK THEME ---
ThemeData getDarkTheme() {
  const Color darkBackground = Color(0xFF0E1117);
  const Color darkSurface = Color(0xFF1B1F29);
  const Color darkTextPrimary = Colors.white;
  const Color darkTextSecondary = Colors.white70;

  return ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: darkBackground,
    primaryColor: kBiruPastel,
    fontFamily: GoogleFonts.poppins().fontFamily,

    // AppBar
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: GoogleFonts.poppins(
        color: darkTextPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
      iconTheme: const IconThemeData(color: Colors.white),
      systemOverlayStyle: SystemUiOverlayStyle.light,
    ),

    // Teks global
    textTheme: TextTheme(
      bodyLarge: GoogleFonts.poppins(
          color: darkTextPrimary, fontSize: 16, fontWeight: FontWeight.w400),
      bodyMedium: GoogleFonts.poppins(
          color: darkTextSecondary, fontSize: 14, fontWeight: FontWeight.w400),
      titleLarge: GoogleFonts.poppins(
          color: darkTextPrimary, fontWeight: FontWeight.w600, fontSize: 24),
      titleMedium: GoogleFonts.poppins(
          color: darkTextPrimary, fontWeight: FontWeight.w500, fontSize: 18),
      labelLarge: GoogleFonts.poppins(
          color: darkTextPrimary, fontWeight: FontWeight.w500, fontSize: 16),
    ),

    // Button
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: kBiruPastel,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),

    // Warna surface & card
    cardColor: darkSurface,
    colorScheme: const ColorScheme.dark(
      primary: kBiruPastel,
      surface: darkSurface,
      onSurface: darkTextPrimary,
    ),
  );
}
