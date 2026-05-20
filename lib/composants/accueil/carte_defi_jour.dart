import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../noyau/theme.dart';

/// Carte du défi quotidien affichée sur l'écran d'accueil
class CarteDefiJour extends StatelessWidget {
  final String titre;
  final String description;
  final String difficulte;
  final int xpRecompense;
  final int dureeMinutes;
  final VoidCallback? onCommencer;

  const CarteDefiJour({
    super.key,
    required this.titre,
    required this.description,
    this.difficulte = 'hard',
    this.xpRecompense = 50,
    this.dureeMinutes = 15,
    this.onCommencer,
  });

  @override
  Widget build(BuildContext context) {
    // Résoudre le texte de difficulté et sa couleur de badge pour correspondre à la capture d'écran
    String labelDifficulte = 'Moyen';
    Color couleurBadgeFond = const Color(0xFFEFF6FF); // Bleu doux par défaut
    Color couleurBadgeTexte = CouleursApp.primaire;

    if (difficulte == 'easy') {
      labelDifficulte = 'Facile';
      couleurBadgeFond = const Color(0xFFE6FDF5);
      couleurBadgeTexte = const Color(0xFF059669);
    } else if (difficulte == 'hard') {
      labelDifficulte = 'Difficile';
      couleurBadgeFond = const Color(0xFFFFEDD5); // Pêche/orange doux
      couleurBadgeTexte = const Color(0xFFC2410C); // Orange foncé
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête : Badge à gauche, Médaille à droite
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Badge de difficulté
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: couleurBadgeFond,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  labelDifficulte,
                  style: GoogleFonts.inter(
                    color: couleurBadgeTexte,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              // Icône médaille / trophée en haut à droite
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: Color(0xFFEFF6FF), // Bleu doux
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(
                    Icons.verified_outlined,
                    color: CouleursApp.primaire,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Titre : "Défi du Jour : [Titre]"
          Text(
            'Défi du Jour : $titre',
            style: GoogleFonts.sora(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF0F172A),
              height: 1.3,
            ),
          ),
          const SizedBox(height: 10),

          // Description
          Text(
            description,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: const Color(0xFF475569),
              height: 1.5,
            ),
          ),
          
          // Ligne de séparation très fine
          const Divider(height: 36, color: Color(0xFFF1F5F9), thickness: 1),

          // Métadonnées (durée + XP) et Bouton Commencer
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Infos temps & XP
              Row(
                children: [
                  const Icon(
                    Icons.access_time_rounded,
                    size: 16,
                    color: Color(0xFF475569),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '$dureeMinutes min',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF475569),
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Icon(
                    Icons.add_circle_outline_rounded,
                    size: 16,
                    color: Color(0xFF475569),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '+$xpRecompense XP',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF475569),
                    ),
                  ),
                ],
              ),
              
              // Bouton Commencer (Outlined Blue)
              OutlinedButton(
                onPressed: onCommencer,
                style: OutlinedButton.styleFrom(
                  foregroundColor: CouleursApp.primaire,
                  side: const BorderSide(color: CouleursApp.primaire, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  elevation: 0,
                ),
                child: Text(
                  'Commencer',
                  style: GoogleFonts.sora(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
