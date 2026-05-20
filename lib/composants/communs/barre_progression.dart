import 'package:flutter/material.dart';
import '../../noyau/theme.dart';

/// Barre de progression animée
///
/// [progression] : valeur entre 0.0 et 1.0
/// [couleur] : couleur de remplissage (défaut : primaire)
/// [hauteur] : épaisseur de la barre (défaut : 6)
class BarreProgression extends StatelessWidget {
  final double progression;
  final Color? couleur;
  final double hauteur;

  const BarreProgression({
    super.key,
    required this.progression,
    this.couleur,
    this.hauteur = 6,
  });

  @override
  Widget build(BuildContext context) {
    final couleurFill = couleur ?? CouleursApp.primaire;
    final valeurClampee = progression.clamp(0.0, 1.0);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: valeurClampee),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (context, valeur, _) {
        return Container(
          height: hauteur,
          decoration: BoxDecoration(
            color: CouleursApp.bordure,
            borderRadius: BorderRadius.circular(99),
          ),
          child: LayoutBuilder(
            builder: (context, contraintes) {
              return Stack(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: contraintes.maxWidth * valeur,
                    decoration: BoxDecoration(
                      color: couleurFill,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
