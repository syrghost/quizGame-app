import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../fournisseurs/fournisseur_quiz.dart';
import '../../fournisseurs/fournisseur_utilisateur.dart';
import '../../fournisseurs/fournisseur_categories.dart';
import '../../noyau/theme.dart';

class EcranResultats extends ConsumerWidget {
  final int correct;
  final int total;
  final int xpGagne;
  final double tempsMoyen;

  const EcranResultats({
    super.key,
    required this.correct,
    required this.total,
    required this.xpGagne,
    required this.tempsMoyen,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quizEtat = ref.watch(quizProvider);
    final quizNotifier = ref.read(quizProvider.notifier);
    final profilAsync = ref.watch(profilProvider);

    final precision = total > 0 ? ((correct / total) * 100).round() : 0;
    final tempsTotal = quizEtat.tempsTotal;
    final minutes = tempsTotal ~/ 60;
    final secondes = tempsTotal % 60;
    final formatTemps =
        '${minutes.toString().padLeft(2, '0')}:${secondes.toString().padLeft(2, '0')}';

    final serie = profilAsync.valueOrNull?.serieCourante ?? 0;
    final pseudo = profilAsync.valueOrNull?.pseudo ?? "Aventurier";

    // Récupérer le nom de la catégorie
    final categoriesAsync = ref.watch(categoriesProvider);
    final nomCategorie = categoriesAsync.maybeWhen(
      data: (cats) {
        final found = cats.where((c) => c.id == quizNotifier.categorieId).toList();
        return found.isNotEmpty ? found.first.nom : 'Quiz';
      },
      orElse: () => 'Quiz',
    );

    // Message dynamique personnalisé de félicitations
    String message = "Beau travail, $pseudo ! Vous maîtrisez les bases de $nomCategorie.";
    if (correct == total && total > 0) {
      message = "Score parfait, $pseudo ! Vous êtes un expert absolu de $nomCategorie !";
    } else if (correct >= (total * 0.8)) {
      message = "Excellent travail, $pseudo ! Vous avez de solides acquis en $nomCategorie.";
    } else if (correct < (total * 0.5)) {
      message = "Ne vous découragez pas, $pseudo ! Continuez à vous entraîner sur $nomCategorie.";
    }

    return Scaffold(
      backgroundColor: CouleursApp.fond,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(36),
              border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // TROPHÉE BLEU
                Container(
                  width: 80,
                  height: 80,
                  decoration: const BoxDecoration(
                    color: Color(0xFFEFF6FF), // Fond bleu très doux #EFF6FF
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.emoji_events_outlined,
                      color: CouleursApp.primaire,
                      size: 38,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // TITRE & DESCRIPTION
                Text(
                  'Quiz Terminé',
                  style: GoogleFonts.sora(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: CouleursApp.texte,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    color: CouleursApp.texteSec,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),

                // XP TOTAL GAGNÉ CARD
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF), // Bleu ciel doux #EFF6FF
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'XP TOTAL GAGNÉ',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF64748B),
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$xpGagne XP',
                        style: GoogleFonts.sora(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: CouleursApp.primaire,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // BONNES RÉPONSES CARD
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF), // Bleu ciel doux #EFF6FF
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'BONNES RÉPONSES',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF64748B),
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$correct / $total',
                        style: GoogleFonts.sora(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: CouleursApp.primaire,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // GRID STATS METRICS BLOCK (Flat card with border)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: _StatItem('Précision', '$precision%')),
                          Expanded(child: _StatItem('Temps Écoulé', formatTemps)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _StatItem(
                              'Temps Moyen/Question',
                              '${tempsMoyen.toStringAsFixed(1)}s',
                            ),
                          ),
                          Expanded(
                            child: _StatItemAvecIcone(
                              'Série',
                              '$serie',
                              Icons.local_fire_department_rounded,
                              const Color(0xFFEA580C),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // VERTICAL PILL BUTTONS STACK
                // Button 1: Refaire le Quiz
                Container(
                  width: double.infinity,
                  height: 54,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: CouleursApp.primaire.withValues(alpha: 0.25),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: () {
                      final cat = quizNotifier.categorieId;
                      quizNotifier.reinitialiser();
                      context.go('/quiz/$cat/difficulte');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: CouleursApp.primaire,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.refresh_rounded, size: 20),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Refaire le Quiz',
                            style: GoogleFonts.sora(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Button 2: Choisir une Nouvelle Catégorie
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: OutlinedButton(
                    onPressed: () {
                      quizNotifier.reinitialiser();
                      context.go('/categories');
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: CouleursApp.primaire,
                      side: const BorderSide(color: CouleursApp.primaire, width: 2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.grid_view_rounded, size: 20),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Choisir une Nouvelle Catégorie',
                            style: GoogleFonts.sora(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Button 3: Voir l'Analyse Détaillée
                TextButton(
                  onPressed: () {
                    quizNotifier.reinitialiser();
                    context.go('/statistiques');
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: CouleursApp.primaire,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "Voir l'Analyse Détaillée",
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: CouleursApp.primaire,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.arrow_forward_rounded, size: 18),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String valeur;

  const _StatItem(this.label, this.valeur);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            color: CouleursApp.texteSec,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          valeur,
          style: GoogleFonts.sora(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: CouleursApp.texte,
          ),
        ),
      ],
    );
  }
}

class _StatItemAvecIcone extends StatelessWidget {
  final String label;
  final String valeur;
  final IconData icone;
  final Color couleurIcone;

  const _StatItemAvecIcone(this.label, this.valeur, this.icone, this.couleurIcone);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            color: CouleursApp.texteSec,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              valeur,
              style: GoogleFonts.sora(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: CouleursApp.texte,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              icone,
              color: couleurIcone,
              size: 18,
            ),
          ],
        ),
      ],
    );
  }
}
