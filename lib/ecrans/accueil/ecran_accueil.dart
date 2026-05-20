import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../fournisseurs/fournisseur_utilisateur.dart';
import '../../fournisseurs/fournisseur_categories.dart';
import '../../composants/accueil/carte_serie.dart';
import '../../composants/accueil/carte_defi_jour.dart';
import '../../composants/accueil/carte_continuer.dart';
import '../../composants/communs/squelette.dart';
import '../../composants/communs/bouton.dart';
import '../../composants/communs/entree_animee.dart';
import '../../noyau/theme.dart';

class EcranAccueil extends ConsumerWidget {
  const EcranAccueil({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profilAsync = ref.watch(profilProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final progressionsAsync = ref.watch(toutesProgressionsProvider);

    return Scaffold(
      backgroundColor: CouleursApp.fond,
      body: SafeArea(
        child: RefreshIndicator(
          color: CouleursApp.primaire,
          onRefresh: () async {
            ref.invalidate(profilProvider);
            ref.invalidate(categoriesProvider);
            ref.invalidate(toutesProgressionsProvider);
            await Future.wait([
              ref.read(profilProvider.future),
              ref.read(categoriesProvider.future),
              ref.read(toutesProgressionsProvider.future),
            ]);
          },
          child: CustomScrollView(
            slivers: [
              // ── HEADER (AppBar transparent) ──────────────────────────
              SliverAppBar(
                backgroundColor: CouleursApp.fond,
                elevation: 0,
                floating: true,
                title: Row(
                  children: [
                    Image.asset(
                      'assets/images/logo.png',
                      width: 28,
                      height: 28,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.code,
                        color: CouleursApp.primaire,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'DevQuiz',
                      style: GoogleFonts.sora(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: CouleursApp.primaire,
                      ),
                    ),
                  ],
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.search, color: CouleursApp.texteSec),
                    onPressed: () {
                      context.go('/categories');
                    },
                  ),
                  const SizedBox(width: 8),
                ],
              ),

              // ── CORPS DE L'ÉCRAN ──────────────────────────────────────
              SliverList(
                delegate: SliverChildListDelegate([
                  // SECTION SALUTATION & BOUTON DÉFI
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                    child: profilAsync.when(
                      data: (profil) => EntreeAnimee(
                        delai: const Duration(milliseconds: 100),
                        enfant: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Ravi de vous revoir, ${profil?.pseudo ?? "Développeur"}',
                              style: GoogleFonts.sora(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Prêt à relever vos défis quotidiens ? Vous êtes sur une série de ${profil?.serieCourante ?? 0} jours consécutifs. Continuez comme ça !',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                color: const Color(0xFF64748B),
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 20),
                            
                            // Bouton "Lancer le Défi du Jour"
                            Container(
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
                                onPressed: () => _lancerQuizAleatoire(context, ref),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: CouleursApp.primaire,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
                                  elevation: 0,
                                ),
                                child: Text(
                                  'Lancer le Défi du Jour',
                                  style: GoogleFonts.sora(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      loading: () => const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Squelette(largeur: 250, hauteur: 32),
                          SizedBox(height: 8),
                          Squelette(largeur: 200, hauteur: 16),
                          SizedBox(height: 20),
                          Squelette(hauteur: 50, radius: 25, largeur: 180),
                        ],
                      ),
                      error: (error, stackTrace) => const Text('Erreur de chargement'),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // CARTE SÉRIE (Terminal Python Clair)
                  profilAsync.when(
                    data: (profil) => EntreeAnimee(
                      delai: const Duration(milliseconds: 200),
                      enfant: CarteSerie(serie: profil?.serieCourante ?? 0),
                    ),
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: Squelette(hauteur: 160, radius: 28),
                    ),
                    error: (error, stackTrace) => const SizedBox.shrink(),
                  ),

                  const SizedBox(height: 24),

                  // CARTE DÉFI DU JOUR
                  EntreeAnimee(
                    delai: const Duration(milliseconds: 300),
                    enfant: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _TitreSection(
                          titre: 'Défi du Jour',
                          onTapToutVoir: () => _afficherDetailDefi(context, ref),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: CarteDefiJour(
                            titre: 'Big O Notation',
                            description:
                                'Analysez la complexité temporelle des algorithmes récursifs. Un sujet classique d\'entretien pour tester votre maîtrise de la performance.',
                            difficulte: 'hard',
                            xpRecompense: 50,
                            dureeMinutes: 15,
                            onCommencer: () => _lancerQuizAleatoire(context, ref),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // SECTION "Continuer l'apprentissage" (Unifiée dans une seule carte blanche)
                  EntreeAnimee(
                    delai: const Duration(milliseconds: 400),
                    enfant: progressionsAsync.when(
                      data: (progressions) {
                        if (progressions.isEmpty) return const SizedBox.shrink();

                        return categoriesAsync.when(
                          data: (cats) {
                            final progAffichees = progressions.take(2).toList();
                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              child: Container(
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
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Continuer l\'apprentissage',
                                          style: GoogleFonts.sora(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: const Color(0xFF0F172A),
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: () => context.go('/categories'),
                                          child: const Icon(
                                            Icons.arrow_forward_rounded,
                                            color: CouleursApp.primaire,
                                            size: 20,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 20),
                                    Column(
                                      children: progAffichees.map((prog) {
                                        final cat = cats.firstWhere(
                                          (c) => c.id == prog.categorieId,
                                          orElse: () => cats.first,
                                        );
                                        final isLast = prog == progAffichees.last;
                                        return Padding(
                                          padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
                                          child: CarteContinuer(
                                            categorie: cat,
                                            progression: prog.pourcentageProgression / 100,
                                            onTap: () => context.push('/quiz/${cat.id}/difficulte'),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                          loading: () => const _SqueletteProgressions(),
                          error: (error, stackTrace) => const SizedBox.shrink(),
                        );
                      },
                      loading: () => const _SqueletteProgressions(),
                      error: (error, stackTrace) => const SizedBox.shrink(),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // SECTION "Catégories populaires"
                  EntreeAnimee(
                    delai: const Duration(milliseconds: 500),
                    enfant: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _TitreSection(
                          titre: 'Catégories populaires',
                          onTapToutVoir: () => context.go('/categories'),
                        ),
                        categoriesAsync.when(
                          data: (cats) {
                            final populaires = cats.take(4).toList();
                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              child: GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  childAspectRatio: 0.95,
                                  crossAxisSpacing: 16,
                                  mainAxisSpacing: 16,
                                ),
                                itemCount: populaires.length,
                                itemBuilder: (context, index) {
                                  final cat = populaires[index];
                                  final iconUrl = cat.officialIconUrl;
                                  
                                  // Résoudre les palettes de couleurs thématiques basées sur l'ID de la catégorie
                                  Color couleurFond = const Color(0xFFEFF6FF); // Bleu par défaut

                                  if (cat.id == 'python') {
                                    couleurFond = const Color(0xFFFEF3C7);
                                  } else if (cat.id == 'javascript' || cat.nom.toLowerCase().contains('java')) {
                                    couleurFond = const Color(0xFFFEF9C3); // Jaune doux
                                  } else if (cat.id == 'react' || cat.nom.toLowerCase().contains('react')) {
                                    couleurFond = const Color(0xFFECFEFF); // Cyan doux
                                  } else if (cat.id == 'sql' || cat.nom.toLowerCase().contains('sql')) {
                                    couleurFond = const Color(0xFFF1F5F9); // Ardoise douce
                                  }

                                  return GestureDetector(
                                    onTap: () => context.push('/quiz/${cat.id}/difficulte'),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(28),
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
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          // Cercle d'icône teinté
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
                                                        cat.icone,
                                                        style: const TextStyle(fontSize: 22),
                                                      ),
                                                    )
                                                  : Text(
                                                      cat.icone,
                                                      style: const TextStyle(fontSize: 22),
                                                    ),
                                            ),
                                          ),
                                          const SizedBox(height: 16),
                                          // Nom de la catégorie
                                          Text(
                                            cat.nom,
                                            style: GoogleFonts.sora(
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold,
                                              color: const Color(0xFF0F172A),
                                            ),
                                            textAlign: TextAlign.center,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 4),
                                          // Nombre de quiz
                                          Text(
                                            '${cat.totalQuestions} quiz',
                                            style: GoogleFonts.inter(
                                              fontSize: 12,
                                              color: const Color(0xFF64748B),
                                              fontWeight: FontWeight.w500,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                          loading: () => Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 0.95,
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                              ),
                              itemCount: 4,
                              itemBuilder: (context, index) => const Squelette(radius: 28),
                            ),
                          ),
                          error: (error, stackTrace) => const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _lancerQuizAleatoire(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.read(categoriesProvider);
    categoriesAsync.whenData((cats) {
      if (cats.isEmpty) return;

      // Choix d'un index basé sur les millisecondes
      final millisecondes = DateTime.now().millisecondsSinceEpoch;
      final indexCat = millisecondes % cats.length;
      final cat = cats[indexCat];

      // Choix d'une difficulté aléatoire
      final difficultes = ['easy', 'medium', 'hard'];
      final indexDiff = millisecondes % difficultes.length;
      final diff = difficultes[indexDiff];

      // Navigation vers le jeu directement avec push pour permettre le retour
      context.push('/quiz/${cat.id}/jeu?difficulty=$diff');
    });
  }

  void _afficherDetailDefi(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Indicateur de glissement
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Icône et Titre
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: CouleursApp.primaireClair,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.emoji_events_rounded,
                      color: CouleursApp.primaire,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Défi du Jour',
                          style: GoogleFonts.sora(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: CouleursApp.texte,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Renouvelé toutes les 24 heures',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: CouleursApp.texteSec,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Description
              Text(
                'Chaque jour, un défi spécial vous attend. Lancez-vous dans un quiz sélectionné au hasard par notre algorithme pour tester vos compétences sur un sujet inattendu et maintenir votre niveau au sommet !',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  height: 1.6,
                  color: CouleursApp.texte,
                ),
              ),
              const SizedBox(height: 24),

              // Récompenses
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: CouleursApp.fond,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: CouleursApp.bordure),
                ),
                child: Column(
                  children: [
                    _buildRewardRow(
                      icone: '🚀',
                      titre: 'XP de base boostée',
                      description: 'Jusqu\'à +40 XP par quiz complété',
                    ),
                    const Divider(height: 24, color: CouleursApp.bordure),
                    _buildRewardRow(
                      icone: '🔥',
                      titre: 'Série préservée',
                      description: 'Ajoute +1 jour consécutif à votre profil',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Boutons
              AppBouton(
                label: 'Relever le défi !',
                onPressed: () {
                  Navigator.pop(context);
                  _lancerQuizAleatoire(context, ref);
                },
                estPrimaire: true,
                icone: Icons.flash_on_rounded,
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Plus tard',
                  style: GoogleFonts.inter(
                    color: CouleursApp.texteSec,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRewardRow({
    required String icone,
    required String titre,
    required String description,
  }) {
    return Row(
      children: [
        Text(
          icone,
          style: const TextStyle(fontSize: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titre,
                style: GoogleFonts.sora(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: CouleursApp.texte,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: CouleursApp.texteSec,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _resoudreCouleur(String hex) {
    try {
      final propre = hex.replaceAll('#', '');
      return Color(int.parse('FF$propre', radix: 16));
    } catch (_) {
      return CouleursApp.primaire;
    }
  }
}

class _TitreSection extends StatelessWidget {
  final String titre;
  final VoidCallback onTapToutVoir;

  const _TitreSection({required this.titre, required this.onTapToutVoir});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            titre,
            style: GoogleFonts.sora(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: CouleursApp.texte,
            ),
          ),
          TextButton(
            onPressed: onTapToutVoir,
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Row(
              children: [
                Text(
                  titre == 'Défi du Jour' ? 'Voir plus' : 'Tout voir',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: CouleursApp.primaire,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.arrow_forward,
                  size: 16,
                  color: CouleursApp.primaire,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SqueletteProgressions extends StatelessWidget {
  const _SqueletteProgressions();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Squelette(hauteur: 72, radius: 16),
          SizedBox(height: 12),
          Squelette(hauteur: 72, radius: 16),
        ],
      ),
    );
  }
}
