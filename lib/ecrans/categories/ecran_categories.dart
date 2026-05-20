import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import '../../fournisseurs/fournisseur_categories.dart';
import '../../composants/categories/item_categorie.dart';
import '../../composants/communs/squelette.dart';
import '../../noyau/theme.dart';

class EcranCategories extends ConsumerStatefulWidget {
  const EcranCategories({super.key});

  @override
  ConsumerState<EcranCategories> createState() => _EcranCategoriesState();
}

class _EcranCategoriesState extends ConsumerState<EcranCategories> {
  final List<String> _filtres = [
    'Tous',
    'Langages',
    'Frameworks',
    'DevOps',
    'Outils'
  ];

  Future<void> _rafraichir() async {
    // Invalide le provider de base pour relancer la requête Supabase
    ref.invalidate(categoriesProvider);
    // On attend que la nouvelle valeur soit disponible
    await ref.read(categoriesProvider.future);
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesResultatProvider);
    final filtreSelectionne = ref.watch(categoriesFiltreesProvider);

    return Scaffold(
      backgroundColor: CouleursApp.fond,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── HEADER ────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
              child: Text(
                'Catégories',
                style: GoogleFonts.sora(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F172A),
                ),
              ),
            ),

            // ── BARRE RECHERCHE ───────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.01),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: TextField(
                  onChanged: (val) => ref.read(rechercheProvider.notifier).state = val,
                  style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF0F172A)),
                  decoration: InputDecoration(
                    hintText: 'Rechercher Python, React, SQL...',
                    hintStyle: GoogleFonts.inter(color: const Color(0xFF94A3B8), fontSize: 14),
                    prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF64748B), size: 20),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: const BorderSide(color: CouleursApp.primaire, width: 1.5),
                    ),
                  ),
                ),
              ),
            ),

            // ── FILTRES HORIZONTAUX ───────────────────────────────────
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: _filtres.map((filtre) {
                  final estActif = filtre == filtreSelectionne;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () {
                        ref.read(categoriesFiltreesProvider.notifier).state = filtre;
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                        decoration: BoxDecoration(
                          color: estActif ? CouleursApp.primaire : Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: estActif ? CouleursApp.primaire : const Color(0xFFE2E8F0),
                            width: 1,
                          ),
                          boxShadow: [
                            if (!estActif)
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.01),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                          ],
                        ),
                        child: Text(
                          filtre,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: estActif ? FontWeight.bold : FontWeight.w500,
                            color: estActif ? Colors.white : const Color(0xFF64748B),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            // ── LISTE CATÉGORIES ──────────────────────────────────────
            Expanded(
              child: RefreshIndicator(
                onRefresh: _rafraichir,
                color: CouleursApp.primaire,
                child: categoriesAsync.when(
                  data: (categories) {
                    if (categories.isEmpty) {
                      return ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(height: MediaQuery.of(context).size.height * 0.2),
                          Center(
                            child: Text(
                              'Aucune catégorie trouvée.',
                              style: GoogleFonts.inter(
                                color: const Color(0xFF64748B),
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ],
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: categories.length,
                      itemBuilder: (context, index) {
                        final categorie = categories[index];
                        return Consumer(
                          builder: (context, ref, child) {
                            final progAsync = ref.watch(progressionProvider(categorie.id));
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12.0),
                              child: ItemCategorie(
                                categorie: categorie,
                                progression: progAsync.valueOrNull,
                                onTap: () => context.push('/quiz/${categorie.id}/difficulte'),
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                  loading: () => ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                    itemCount: 5,
                    itemBuilder: (context, index) => const Padding(
                      padding: EdgeInsets.only(bottom: 12.0),
                      child: Squelette(hauteur: 100, radius: 24),
                    ),
                  ),
                  error: (e, _) => Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Erreur de chargement',
                          style: TextStyle(color: CouleursApp.erreur, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _rafraichir,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: CouleursApp.erreur,
                          ),
                          child: const Text('Réessayer', style: TextStyle(color: Colors.white)),
                        )
                      ],
                    ),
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
