import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../fournisseurs/fournisseur_auth.dart';
import '../fournisseurs/fournisseur_utilisateur.dart';
import '../noyau/theme.dart';

import '../ecrans/auth/ecran_connexion.dart';
import '../ecrans/auth/ecran_pseudo.dart';
import '../ecrans/accueil/ecran_accueil.dart';
import '../ecrans/categories/ecran_categories.dart';
import '../ecrans/statistiques/ecran_statistiques.dart';
import '../ecrans/parametres/ecran_parametres.dart';
import '../ecrans/quiz/ecran_difficulte.dart';
import '../ecrans/quiz/ecran_jeu.dart';
import '../ecrans/quiz/ecran_resultats.dart';

/// Noms de routes nommées
class Routes {
  static const String connexion = '/connexion';
  static const String pseudo = '/pseudo';
  static const String accueil = '/accueil';
  static const String categories = '/categories';
  static const String statistiques = '/statistiques';
  static const String parametres = '/parametres';
  static const String difficulte = '/quiz/:categoryId/difficulte';
  static const String jeu = '/quiz/:categoryId/jeu';
  static const String resultats = '/quiz/resultats';
}

/// Provider pour le routeur
final routeurProvider = Provider<GoRouter>((ref) {
  // IMPORTANT: On écoute l'état d'authentification. 
  // Au démarrage, Supabase récupère la session du stockage local de manière asynchrone.
  // En "regardant" authStateProvider, le routeur se reconstruira dès que la session est chargée.
  ref.watch(authStateProvider);
  
  return creerRouteur(ref);
});

/// Crée le routeur GoRouter en ayant accès aux providers Riverpod
GoRouter creerRouteur(Ref ref) {
  return GoRouter(
    initialLocation: Routes.accueil, // On privilégie l'accueil au démarrage
    redirect: (context, state) {
      final authAsync = ref.read(authStateProvider);
      final utilisateur = ref.read(utilisateurConnecteProvider);
      final profilAsync = ref.read(profilProvider);

      // Pendant le chargement initial de la session Supabase → on ne redirige pas encore
      if (authAsync.isLoading) return null;

      final estConnecte = utilisateur != null;
      final versConnexion = state.matchedLocation == Routes.connexion;
      final versPseudo = state.matchedLocation == Routes.pseudo;

      // Cas 1 : Non connecté et tente d'accéder à une page protégée → redirection connexion
      if (!estConnecte && !versConnexion) {
        return Routes.connexion;
      }

      // Cas 2 : Connecté mais se trouve sur la page de connexion → redirection accueil
      if (estConnecte && versConnexion) {
        return Routes.accueil;
      }

      // Cas 3 : Connecté mais profil sans pseudo → redirection vers le choix du pseudo
      if (estConnecte && !versPseudo) {
        final profil = profilAsync.valueOrNull;
        // On attend que le profil soit chargé pour vérifier le pseudo
        if (profil != null && profil.pseudo.isEmpty) {
          return Routes.pseudo;
        }
      }

      return null;
    },
    routes: [
      // ── Authentification ──────────────────────────────────────────
      GoRoute(
        path: Routes.connexion,
        name: 'connexion',
        builder: (context, state) => const EcranConnexion(),
      ),
      GoRoute(
        path: Routes.pseudo,
        name: 'pseudo',
        builder: (context, state) => const EcranPseudo(),
      ),

      // ── Shell (app principale avec Bottom Nav) ────────────────────
      ShellRoute(
        routes: [
          GoRoute(
            path: Routes.accueil,
            name: 'accueil',
            builder: (context, state) => const EcranAccueil(),
          ),
          GoRoute(
            path: Routes.categories,
            name: 'categories',
            builder: (context, state) => const EcranCategories(),
          ),
          GoRoute(
            path: Routes.statistiques,
            name: 'statistiques',
            builder: (context, state) => const EcranStatistiques(),
          ),
          GoRoute(
            path: Routes.parametres,
            name: 'parametres',
            builder: (context, state) => const EcranParametres(),
          ),
        ],
        builder: (context, state, child) {
          return _CoquilleNavigation(state: state, child: child);
        },
      ),

      // ── Quiz ──────────────────────────────────────────────────────
      GoRoute(
        path: '/quiz/:categoryId/difficulte',
        name: 'difficulte',
        pageBuilder: (context, state) {
          final categorieId = state.pathParameters['categoryId'] ?? '';
          return CustomTransitionPage<void>(
            key: state.pageKey,
            child: EcranDifficulte(categorieId: categorieId),
            transitionsBuilder: (context, animation, secondaryAnimation, child) =>
                SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(1.0, 0.0),
                end: Offset.zero,
              ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
              child: child,
            ),
          );
        },
      ),
      GoRoute(
        path: '/quiz/:categoryId/jeu',
        name: 'jeu',
        pageBuilder: (context, state) {
          final categorieId = state.pathParameters['categoryId'] ?? '';
          final difficulty =
              state.uri.queryParameters['difficulty'] ?? 'easy';
          return CustomTransitionPage<void>(
            key: state.pageKey,
            child: EcranJeu(categorieId: categorieId, difficulty: difficulty),
            transitionsBuilder: (context, animation, secondaryAnimation, child) =>
                FadeTransition(opacity: animation, child: child),
          );
        },
      ),
      GoRoute(
        path: Routes.resultats,
        name: 'resultats',
        pageBuilder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return CustomTransitionPage<void>(
            key: state.pageKey,
            child: EcranResultats(
              correct: extra['correct'] as int? ?? 0,
              total: extra['total'] as int? ?? 0,
              xpGagne: extra['xpGagne'] as int? ?? 0,
              tempsMoyen: (extra['tempsMoyen'] as num?)?.toDouble() ?? 0,
            ),
            transitionsBuilder: (context, animation, secondaryAnimation, child) =>
                ScaleTransition(
              scale: Tween<double>(begin: 0.9, end: 1.0).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
              ),
              child: FadeTransition(opacity: animation, child: child),
            ),
          );
        },
      ),
    ],
  );
}

// ─── Bottom Navigation Shell ──────────────────────────────────────────────────

/// Destination de la barre de navigation
class _DestinationNav {
  final String route;
  final IconData icone;
  final IconData iconeActive;
  final String label;

  const _DestinationNav({
    required this.route,
    required this.icone,
    required this.iconeActive,
    required this.label,
  });
}

const List<_DestinationNav> _destinations = [
  _DestinationNav(
    route: Routes.accueil,
    icone: Icons.home_outlined,
    iconeActive: Icons.home_rounded,
    label: 'Accueil',
  ),
  _DestinationNav(
    route: Routes.categories,
    icone: Icons.grid_view_outlined,
    iconeActive: Icons.grid_view_rounded,
    label: 'Catégories',
  ),
  _DestinationNav(
    route: Routes.statistiques,
    icone: Icons.bar_chart_outlined,
    iconeActive: Icons.bar_chart_rounded,
    label: 'Stats',
  ),
  _DestinationNav(
    route: Routes.parametres,
    icone: Icons.settings_outlined,
    iconeActive: Icons.settings_rounded,
    label: 'Paramètres',
  ),
];

/// Coquille principale avec Bottom Navigation Bar
class _CoquilleNavigation extends StatelessWidget {
  final Widget child;
  final GoRouterState state;

  const _CoquilleNavigation({required this.state, required this.child});

  int _indexActuel() {
    final location = state.matchedLocation;
    for (int i = 0; i < _destinations.length; i++) {
      if (location.startsWith(_destinations[i].route)) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final indexActuel = _indexActuel();

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: CouleursApp.bordure, width: 1),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 64,
            child: Row(
              children: List.generate(_destinations.length, (index) {
                final dest = _destinations[index];
                final estActif = index == indexActuel;

                return Expanded(
                  child: InkWell(
                    onTap: () => context.go(dest.route),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeInOut,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Fond arrondi pour l'icône active
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 4),
                            decoration: BoxDecoration(
                              color: estActif
                                  ? CouleursApp.primaireClair
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Icon(
                              estActif ? dest.iconeActive : dest.icone,
                              color: estActif
                                  ? CouleursApp.primaire
                                  : const Color(0xFF94A3B8),
                              size: 22,
                            ),
                          ),
                          const SizedBox(height: 2),
                          // Label
                          Text(
                            dest.label,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: estActif
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                              color: estActif
                                  ? CouleursApp.primaire
                                  : const Color(0xFF94A3B8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
