import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../fournisseurs/fournisseur_categories.dart';
import '../../noyau/theme.dart';

class EcranDifficulte extends ConsumerStatefulWidget {
  final String categorieId;
  const EcranDifficulte({super.key, required this.categorieId});

  @override
  ConsumerState<EcranDifficulte> createState() => _EcranDifficulteState();
}

class _EcranDifficulteState extends ConsumerState<EcranDifficulte> {
  // Sélectionner 'medium' par défaut pour correspondre exactement à la capture d'écran !
  String? _difficulteSelectionnee = 'medium';

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);

    // Récupérer le nom de la catégorie pour l'AppBar et le sous-titre
    final nomCategorie = categoriesAsync.maybeWhen(
      data: (cats) {
        final found = cats.where((c) => c.id == widget.categorieId).toList();
        return found.isNotEmpty ? found.first.nom : 'Difficulté';
      },
      orElse: () => 'Chargement...',
    );

    // Recommander le niveau moyen par défaut
    const recommandeMoyen = true;

    return Scaffold(
      backgroundColor: CouleursApp.fond, // Fond doux #F8FAFC
      appBar: AppBar(
        backgroundColor: CouleursApp.fond,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: CouleursApp.texte, size: 24),
          onPressed: () => context.pop(),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.code_rounded, color: CouleursApp.primaire, size: 24),
            const SizedBox(width: 8),
            Text(
              nomCategorie,
              style: GoogleFonts.sora(
                color: CouleursApp.primaire,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded, color: CouleursApp.texteSec, size: 24),
            onPressed: () {},
          ),
        ],
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ── EN-TÊTE CENTRÉ ──────────────────────────────────────
            Text(
              'Choisissez votre difficulté',
              style: GoogleFonts.sora(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: CouleursApp.texte,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              'Sélectionnez le niveau qui correspond le mieux à vos compétences actuelles en $nomCategorie pour commencer le défi.',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: CouleursApp.texteSec,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),

            // ── CARDS DE DIFFICULTÉ ──────────────────────────────────
            _CarteDifficulte(
              id: 'easy',
              titre: 'Facile',
              description:
                  'Pour les débutants. Parfait pour réviser les bases comme les boucles et les variables.',
              actionTexte: 'EXPLORER LES BASES',
              estSelectionne: _difficulteSelectionnee == 'easy',
              couleurIcone: const Color(0xFF059669),
              couleurFondIcone: const Color(0xFFE6FDF5),
              iconeData: Icons.spa_rounded,
              onTap: () => setState(() => _difficulteSelectionnee = 'easy'),
            ),
            const SizedBox(height: 16),

            _CarteDifficulte(
              id: 'medium',
              titre: 'Moyen',
              description:
                  'Concepts intermédiaires. Testez vos connaissances sur les décorateurs, la POO et les générateurs.',
              actionTexte: 'ÉLEVEZ VOTRE NIVEAU',
              estSelectionne: _difficulteSelectionnee == 'medium',
              estRecommande: recommandeMoyen,
              couleurIcone: CouleursApp.primaire,
              couleurFondIcone: const Color(0xFFEFF6FF),
              iconeData: Icons.settings_rounded,
              onTap: () => setState(() => _difficulteSelectionnee = 'medium'),
            ),
            const SizedBox(height: 16),

            _CarteDifficulte(
              id: 'hard',
              titre: 'Difficile',
              description:
                  'Défis avancés. Pour les experts souhaitant maîtriser le threading, l\'asyncio et les métaprogrammations.',
              actionTexte: 'RELEVEZ LE DÉFI',
              estSelectionne: _difficulteSelectionnee == 'hard',
              couleurIcone: const Color(0xFFEA580C),
              couleurFondIcone: const Color(0xFFFFF7ED),
              iconeData: Icons.bolt_rounded,
              onTap: () => setState(() => _difficulteSelectionnee = 'hard'),
            ),
            const SizedBox(height: 28),

            // ── CARD INFO "Prêt à coder ?" ──────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 26),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF), // Bleu doux
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Text(
                    'Prêt à coder ?',
                    style: GoogleFonts.sora(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: CouleursApp.primaire,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Chaque quiz est chronométré pour simuler des conditions d\'entretien technique réelles.',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: const Color(0xFF475569),
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        decoration: const BoxDecoration(
          color: CouleursApp.fond, // Seamless bottom background
        ),
        child: SafeArea(
          child: Container(
            width: double.infinity,
            height: 54,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                if (_difficulteSelectionnee != null)
                  BoxShadow(
                    color: CouleursApp.primaire.withValues(alpha: 0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
              ],
            ),
            child: ElevatedButton(
              onPressed: _difficulteSelectionnee == null
                  ? null
                  : () {
                      context.push(
                        '/quiz/${widget.categorieId}/jeu?difficulty=$_difficulteSelectionnee',
                      );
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
                  Text(
                    'Commencer le Quiz',
                    style: GoogleFonts.sora(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.play_arrow_rounded, size: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CarteDifficulte extends StatelessWidget {
  final String id;
  final String titre;
  final String description;
  final String actionTexte;
  final bool estSelectionne;
  final bool estRecommande;
  final Color couleurIcone;
  final Color couleurFondIcone;
  final IconData iconeData;
  final VoidCallback onTap;

  const _CarteDifficulte({
    required this.id,
    required this.titre,
    required this.description,
    required this.actionTexte,
    required this.estSelectionne,
    this.estRecommande = false,
    required this.couleurIcone,
    required this.couleurFondIcone,
    required this.iconeData,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: estSelectionne ? const Color(0xFFEFF6FF) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: estSelectionne ? CouleursApp.primaire : const Color(0xFFE2E8F0),
            width: estSelectionne ? 2.0 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ICÔNE CIRCULAIRE
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: estSelectionne ? CouleursApp.primaire : couleurFondIcone,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Icon(
                      iconeData,
                      color: estSelectionne ? Colors.white : couleurIcone,
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // TITRE
                Text(
                  titre,
                  style: GoogleFonts.sora(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: CouleursApp.texte,
                  ),
                ),
                const SizedBox(height: 6),

                // DESCRIPTION
                Text(
                  description,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: CouleursApp.texteSec,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),

                // ACTION LINK
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      actionTexte,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: CouleursApp.primaire,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      color: CouleursApp.primaire,
                      size: 14,
                    ),
                  ],
                ),
              ],
            ),
            if (estRecommande)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: CouleursApp.primaire,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'RECOMMANDÉ',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
