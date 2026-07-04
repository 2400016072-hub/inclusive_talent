import 'package:flutter/material.dart';

/// Palet warna berdasarkan tipe akun.
/// Pelamar = ungu elegan; Perusahaan = biru elegan.
class AppColors {
  // Pelamar (ungu elegan)
  static const Color userPrimary = Color(0xFF6D28D9);
  static const Color userPrimaryDark = Color(0xFF4C1D95);
  static const Color userAccent = Color(0xFFA78BFA);
  static const Color userSoft = Color(0xFFF5F3FF);

  // Perusahaan (biru elegan)
  static const Color companyPrimary = Color(0xFF1D4ED8);
  static const Color companyPrimaryDark = Color(0xFF1E3A8A);
  static const Color companyAccent = Color(0xFF60A5FA);
  static const Color companySoft = Color(0xFFEFF6FF);

  static const Color bg = Color(0xFFF7F8FC);
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFF59E0B);
}

class AppTheme {
  // Warna default (dipakai untuk login/register/splash)
  static const Color primary = AppColors.userPrimary;

  static ThemeData get theme => buildTheme(AppColors.userPrimary);

  static ThemeData buildTheme(Color seed) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: seed,
        primary: seed,
      ),
      scaffoldBackgroundColor: AppColors.bg,
      fontFamily: 'Roboto',
    );

    return base.copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: seed,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: seed, width: 1.6),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: seed,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0xFFEDF1F7)),
        ),
      ),
    );
  }
}
