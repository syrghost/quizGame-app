import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../communs/bloc_code.dart';

/// Carte de la série (streak) affichée sur l'écran d'accueil
///
/// Affiche un terminal Python simulé montrant la série de jours consécutifs.
class CarteSerie extends StatelessWidget {
  final int serie;

  const CarteSerie({super.key, required this.serie});

  @override
  Widget build(BuildContext context) {
    // Code python stylisé en anglais pour faire authentique terminal
    final codeStreakPython =
        'def check_streak(user):\n'
        '    return $serie  # Continuez comme ça !';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF), // Bleu doux
        borderRadius: BorderRadius.circular(28),
      ),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: streak.py + icon
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'streak.py',
                  style: GoogleFonts.firaCode(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF64748B),
                  ),
                ),
                const Icon(
                  Icons.article_outlined,
                  color: Color(0xFF94A3B8),
                  size: 16,
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Bloc de code coloré en mode clair
            BlocCode(
              code: codeStreakPython,
              estSombre: false,
            ),
          ],
        ),
      ),
    );
  }
}
