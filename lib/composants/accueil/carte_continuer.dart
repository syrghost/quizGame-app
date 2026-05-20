import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import '../communs/barre_progression.dart';
import '../../modeles/categorie.dart';
import '../../noyau/theme.dart';

/// Item "Continuer l'apprentissage" sur l'écran d'accueil
///
/// Affiche le nom de la catégorie, la progression et un bouton →.
class CarteContinuer extends StatelessWidget {
  final Categorie categorie;
  final double progression; // 0.0 à 1.0
  final VoidCallback? onTap;

  const CarteContinuer({
    super.key,
    required this.categorie,
    required this.progression,
    this.onTap,
  });

  /// Résout la couleur hex depuis la chaîne Supabase (#RRGGBB)
  Color _resoudreCouleur(String hex) {
    try {
      final propre = hex.replaceAll('#', '');
      return Color(int.parse('FF$propre', radix: 16));
    } catch (_) {
      return CouleursApp.primaire;
    }
  }

  @override
  Widget build(BuildContext context) {
    final pourcentage = (progression * 100).round();
    final iconUrl = categorie.officialIconUrl;
    final couleurCat = _resoudreCouleur(categorie.couleur);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF6FF), // Soft blue tint
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Row with Icon, Title and Arrow
            Row(
              children: [
                // Petit container pour l'icône
                Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: iconUrl != null
                        ? SvgPicture.network(
                            iconUrl,
                            width: 18,
                            height: 18,
                            placeholderBuilder: (context) => Text(
                              categorie.icone,
                              style: const TextStyle(fontSize: 14),
                            ),
                          )
                        : Text(
                            categorie.icone,
                            style: const TextStyle(fontSize: 14),
                          ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    categorie.nom,
                    style: GoogleFonts.sora(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF0F172A),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_rounded,
                  color: Color(0xFF64748B),
                  size: 16,
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Progress bar
            BarreProgression(
              progression: progression,
              couleur: couleurCat,
              hauteur: 6,
            ),
            const SizedBox(height: 8),

            // Percentage Text
            Text(
              '$pourcentage% Complété',
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
