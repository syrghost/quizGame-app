import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../noyau/theme.dart';

/// Widget squelette animé (shimmer) pour les états de chargement
///
/// [largeur] : largeur (null = pleine largeur)
/// [hauteur] : hauteur du bloc (défaut : 16)
/// [radius] : rayon des coins (défaut : 8)
class Squelette extends StatelessWidget {
  final double? largeur;
  final double hauteur;
  final double radius;

  const Squelette({
    super.key,
    this.largeur,
    this.hauteur = 16,
    this.radius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: CouleursApp.bordure,       // #E2E8F0
      highlightColor: CouleursApp.fond,     // #F8FAFC
      period: const Duration(milliseconds: 1200),
      child: Container(
        width: largeur,
        height: hauteur,
        decoration: BoxDecoration(
          color: CouleursApp.bordure,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}

/// Variante carte squelette pour les listes de catégories
class SqueletteCategorie extends StatelessWidget {
  const SqueletteCategorie({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Squelette(largeur: 44, hauteur: 44, radius: 22),
              SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Squelette(largeur: 120, hauteur: 14),
                  SizedBox(height: 6),
                  Squelette(largeur: 80, hauteur: 11),
                ],
              ),
              Spacer(),
              Squelette(largeur: 56, hauteur: 24, radius: 12),
            ],
          ),
          SizedBox(height: 14),
          Squelette(hauteur: 6, radius: 99),
        ],
      ),
    );
  }
}
