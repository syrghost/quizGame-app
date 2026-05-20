import 'package:flutter/material.dart';
import '../../noyau/theme.dart';

/// Badge coloré indiquant le niveau de difficulté ou de compétence
///
/// Accepte les valeurs Supabase : 'easy', 'medium', 'hard'
/// Ainsi que les niveaux badge : 'Débutant', 'Intermédiaire', 'Avancé', 'Expert'
class BadgeDifficulte extends StatelessWidget {
  final String difficulte;

  const BadgeDifficulte({super.key, required this.difficulte});

  _BadgeStyle _resoudreStyle() {
    switch (difficulte.toLowerCase()) {
      case 'easy':
      case 'débutant':
      case 'debutant':
        return const _BadgeStyle(
          fond: CouleursApp.facileFond,
          texte: CouleursApp.facileTexte,
          label: 'Facile',
        );
      case 'medium':
      case 'intermédiaire':
      case 'intermediaire':
        return const _BadgeStyle(
          fond: CouleursApp.moyenFond,
          texte: CouleursApp.moyenTexte,
          label: 'Moyen',
        );
      case 'hard':
      case 'avancé':
      case 'avance':
      case 'expert':
        return const _BadgeStyle(
          fond: CouleursApp.difficileFond,
          texte: CouleursApp.difficileTexte,
          label: 'Difficile',
        );
      default:
        return const _BadgeStyle(
          fond: CouleursApp.facileFond,
          texte: CouleursApp.facileTexte,
          label: 'Facile',
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final style = _resoudreStyle();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: style.fond,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        style.label,
        style: TextStyle(
          color: style.texte,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class _BadgeStyle {
  final Color fond;
  final Color texte;
  final String label;

  const _BadgeStyle({
    required this.fond,
    required this.texte,
    required this.label,
  });
}
