import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import '../communs/barre_progression.dart';
import '../../modeles/categorie.dart';
import '../../modeles/progression.dart';
import '../../noyau/theme.dart';

/// Card d'une catégorie dans la liste des catégories
///
/// Affiche le nom, l'icône, le badge de niveau et la barre de progression.
class ItemCategorie extends StatelessWidget {
  final Categorie categorie;
  final Progression? progression;
  final VoidCallback? onTap;

  const ItemCategorie({
    super.key,
    required this.categorie,
    this.progression,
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

  /// Calcule le libellé de badge selon le % de progression
  String _niveauBadge(double pct) {
    if (pct >= 80) return 'Expert';
    if (pct >= 50) return 'Avancé';
    if (pct >= 20) return 'Intermédiaire';
    return 'Débutant';
  }

  /// Construit le badge de niveau premium avec icône intégrée conforme à la capture d'écran
  Widget _buildLevelBadge(String niveau) {
    Color bg = const Color(0xFFEFF6FF);
    Color txt = CouleursApp.primaire;
    IconData icon = Icons.star_outline_rounded;

    if (niveau == 'Débutant') {
      bg = const Color(0xFFE6FDF5);
      txt = const Color(0xFF059669);
      icon = Icons.star_outline_rounded;
    } else if (niveau == 'Intermédiaire') {
      bg = const Color(0xFFEFF6FF);
      txt = const Color(0xFF1D4ED8);
      icon = Icons.settings_rounded;
    } else if (niveau == 'Avancé') {
      bg = const Color(0xFFFFF7ED);
      txt = const Color(0xFFC2410C);
      icon = Icons.bolt_rounded;
    } else if (niveau == 'Expert') {
      bg = const Color(0xFFFEE2E2);
      txt = const Color(0xFFDC2626);
      icon = Icons.emoji_events_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: txt),
          const SizedBox(width: 4),
          Text(
            niveau,
            style: GoogleFonts.inter(
              color: txt,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final couleurFond = _resoudreCouleur(categorie.couleurFond);
    final couleurIcone = _resoudreCouleur(categorie.couleur);
    final pct = progression?.pourcentageProgression ?? 0.0;
    final progressionNormalisee = (pct / 100).clamp(0.0, 1.0);
    final nombreQuizzes = categorie.totalQuestions;
    final iconUrl = categorie.officialIconUrl;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.01),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Container 48px rond, fond bg_color teinté
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: couleurFond,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: iconUrl != null
                    ? SvgPicture.network(
                        iconUrl,
                        width: 24,
                        height: 24,
                        placeholderBuilder: (context) => Text(
                          categorie.icone,
                          style: const TextStyle(fontSize: 22),
                        ),
                      )
                    : Text(
                        categorie.icone,
                        style: const TextStyle(fontSize: 22),
                      ),
              ),
            ),
            const SizedBox(width: 14),

            // Expanded Column
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Row : Nom + Spacer + Badge
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          categorie.nom,
                          style: GoogleFonts.sora(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF0F172A),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _buildLevelBadge(_niveauBadge(pct)),
                    ],
                  ),
                  const SizedBox(height: 2),

                  // Sous-titre
                  Text(
                    '$nombreQuizzes quiz',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: const Color(0xFF64748B),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Ligne "Progression" + pourcentage
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Progression',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: const Color(0xFF64748B),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '${pct.round()}%',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Barre de progression
                  BarreProgression(
                    progression: progressionNormalisee,
                    couleur: couleurIcone,
                    hauteur: 6,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
