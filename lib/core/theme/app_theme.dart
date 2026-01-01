import 'package:flutter/material.dart';
import 'app_pallete.dart';

class AppTheme {
  // --- TEMA TERANG (LIGHT) ---
  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppPallete.greenPrimary,
      brightness: Brightness.light,
      surface: AppPallete.lightBackground, // Warna background halaman
    ),
    scaffoldBackgroundColor: AppPallete.lightBackground,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppPallete.greenPrimary,
      foregroundColor: Colors.white, // Warna teks/icon di appbar
      elevation: 0,
    ),
    // Kamu bisa tambah styling tombol, input text, dll disini
  );

  // --- TEMA GELAP (DARK) ---
  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppPallete.greenPrimary, // Tetap hijau basenya
      brightness: Brightness.dark,
      surface: AppPallete.darkBackground,
    ),
    scaffoldBackgroundColor: AppPallete.darkBackground,
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF0D3312), // Hijau yang jauuh lebih gelap
      foregroundColor: Colors.white,
      elevation: 0,
    ),
  );
}
