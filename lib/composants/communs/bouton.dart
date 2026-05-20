import 'package:flutter/material.dart';
import '../../noyau/theme.dart';

/// Bouton principal de l'application
///
/// [estPrimaire] : fond bleu #1D4ED8 (true) ou outline (false)
/// [estChargement] : affiche un spinner à la place du label
/// [icone] : icône optionnelle affichée à gauche du label
class AppBouton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool estPrimaire;
  final bool estChargement;
  final IconData? icone;

  final bool pleineLargeur;

  const AppBouton({
    super.key,
    required this.label,
    required this.onPressed,
    this.estPrimaire = true,
    this.estChargement = false,
    this.pleineLargeur = true,
    this.icone,
  });

  @override
  Widget build(BuildContext context) {
    final contenu = estChargement
        ? SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: estPrimaire ? Colors.white : CouleursApp.primaire,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icone != null) ...[
                Icon(icone, size: 20),
                const SizedBox(width: 8),
              ],
              Text(label),
            ],
          );

    if (estPrimaire) {
      return SizedBox(
        width: pleineLargeur ? double.infinity : null,
        height: 56,
        child: ElevatedButton(
          onPressed: estChargement ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: CouleursApp.primaire,
            foregroundColor: Colors.white,
            disabledBackgroundColor: CouleursApp.primaire.withValues(alpha: 0.6),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          child: contenu,
        ),
      );
    }

    // Style outline
    return SizedBox(
      width: pleineLargeur ? double.infinity : null,
      height: 56,
      child: OutlinedButton(
        onPressed: estChargement ? null : onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: CouleursApp.primaire,
          side: const BorderSide(color: CouleursApp.primaire, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        child: contenu,
      ),
    );
  }
}
