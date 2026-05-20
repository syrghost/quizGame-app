import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Couleurs de l'application DevQuiz
class CouleursApp {
  // Couleurs principales
  static const Color primaire = Color(0xFF1D4ED8);
  static const Color primaireClair = Color(0xFFEFF6FF);

  // Fond et surface
  static const Color fond = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color bordure = Color(0xFFE2E8F0);

  // Texte
  static const Color texte = Color(0xFF0F172A);
  static const Color texteSec = Color(0xFF64748B);

  // Difficulté — Facile
  static const Color facile = Color(0xFF10B981);
  static const Color facileFond = Color(0xFFECFDF5);
  static const Color facileTexte = Color(0xFF065F46);

  // Difficulté — Moyen
  static const Color moyen = Color(0xFFF59E0B);
  static const Color moyenFond = Color(0xFFFFFBEB);
  static const Color moyenTexte = Color(0xFF92400E);

  // Difficulté — Difficile
  static const Color difficile = Color(0xFFEF4444);
  static const Color difficileFond = Color(0xFFFEF2F2);
  static const Color difficileTexte = Color(0xFF991B1B);

  // États
  static const Color succes = Color(0xFF10B981);
  static const Color erreur = Color(0xFFEF4444);
}

/// Thème complet de l'application
class ThemeApp {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: CouleursApp.fond,
      colorScheme: const ColorScheme.light(
        primary: CouleursApp.primaire,
        onPrimary: Colors.white,
        secondary: CouleursApp.primaireClair,
        surface: CouleursApp.surface,
        onSurface: CouleursApp.texte,
        error: CouleursApp.erreur,
        outline: CouleursApp.bordure,
      ),

      // AppBar
      appBarTheme: AppBarTheme(
        backgroundColor: CouleursApp.surface,
        foregroundColor: CouleursApp.texte,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.sora(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: CouleursApp.texte,
        ),
      ),

      // Texte
      textTheme: TextTheme(
        // Titres avec Sora
        displayLarge: GoogleFonts.sora(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: CouleursApp.texte,
        ),
        displayMedium: GoogleFonts.sora(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: CouleursApp.texte,
        ),
        displaySmall: GoogleFonts.sora(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: CouleursApp.texte,
        ),
        headlineLarge: GoogleFonts.sora(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: CouleursApp.texte,
        ),
        headlineMedium: GoogleFonts.sora(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: CouleursApp.texte,
        ),
        headlineSmall: GoogleFonts.sora(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: CouleursApp.texte,
        ),
        titleLarge: GoogleFonts.sora(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: CouleursApp.texte,
        ),
        titleMedium: GoogleFonts.sora(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: CouleursApp.texte,
        ),
        titleSmall: GoogleFonts.sora(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: CouleursApp.texte,
        ),

        // Corps avec Inter
        bodyLarge: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.normal,
          color: CouleursApp.texte,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.normal,
          color: CouleursApp.texte,
        ),
        bodySmall: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.normal,
          color: CouleursApp.texteSec,
        ),

        // Labels avec Inter
        labelLarge: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: CouleursApp.texte,
        ),
        labelMedium: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: CouleursApp.texteSec,
        ),
        labelSmall: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: CouleursApp.texteSec,
        ),
      ),

      // Boutons élevés
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: CouleursApp.primaire,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.sora(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // Boutons texte
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: CouleursApp.primaire,
          textStyle: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),

      // Boutons outline
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: CouleursApp.primaire,
          side: const BorderSide(color: CouleursApp.bordure),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.sora(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // Cartes
      cardTheme: CardThemeData(
        color: CouleursApp.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: CouleursApp.bordure, width: 1),
        ),
        margin: const EdgeInsets.symmetric(vertical: 6),
      ),

      // Champs de texte
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: CouleursApp.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: CouleursApp.bordure),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: CouleursApp.bordure),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: CouleursApp.primaire, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: CouleursApp.erreur),
        ),
        hintStyle: GoogleFonts.inter(
          fontSize: 14,
          color: CouleursApp.texteSec,
        ),
      ),

      // Divider
      dividerTheme: const DividerThemeData(
        color: CouleursApp.bordure,
        thickness: 1,
        space: 1,
      ),

      // Bottom Navigation
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: CouleursApp.surface,
        selectedItemColor: CouleursApp.primaire,
        unselectedItemColor: CouleursApp.texteSec,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.normal,
        ),
      ),
    );
  }
}
