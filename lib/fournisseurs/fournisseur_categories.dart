import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../modeles/categorie.dart';
import '../modeles/progression.dart';
import '../services/service_categories.dart';
import 'fournisseur_auth.dart';

/// Instance du service catégories
final serviceCategoriesProvider = Provider<ServiceCategories>((ref) {
  return ServiceCategories();
});

/// Liste de toutes les catégories
final categoriesProvider = FutureProvider<List<Categorie>>((ref) async {
  final service = ref.read(serviceCategoriesProvider);
  return service.getCategories();
});

/// Progression de l'utilisateur pour une catégorie donnée
final progressionProvider =
    FutureProvider.family<Progression?, String>((ref, categoryId) async {
  final utilisateur = ref.watch(utilisateurConnecteProvider);
  if (utilisateur == null) return null;

  final service = ref.read(serviceCategoriesProvider);
  return service.getProgressionCategorie(utilisateur.id, categoryId);
});

/// Toutes les progressions de l'utilisateur connecté
final toutesProgressionsProvider =
    FutureProvider<List<Progression>>((ref) async {
  final utilisateur = ref.watch(utilisateurConnecteProvider);
  if (utilisateur == null) return [];

  final service = ref.read(serviceCategoriesProvider);
  return service.getProgressionUtilisateur(utilisateur.id);
});

/// Filtre actif pour les catégories ("Tous", "Langages", etc.)
final categoriesFiltreesProvider = StateProvider<String>((ref) => 'Tous');

/// Texte de recherche pour filtrer les catégories
final rechercheProvider = StateProvider<String>((ref) => '');

/// Mapping des filtres
const _mappingFiltres = {
  'Langages': ['python', 'javascript', 'typescript', 'rust', 'go'],
  'Frameworks': ['react'],
  'DevOps': ['docker', 'git'],
  'Outils': ['sql', 'algorithms', 'css'],
};

/// Catégories filtrées selon la recherche et le filtre actif
final categoriesResultatProvider = Provider<AsyncValue<List<Categorie>>>((ref) {
  final categoriesAsync = ref.watch(categoriesProvider);
  final recherche = ref.watch(rechercheProvider).toLowerCase();
  final filtre = ref.watch(categoriesFiltreesProvider);

  return categoriesAsync.whenData((categories) {
    var resultat = categories;

    // Filtrer par recherche textuelle
    if (recherche.isNotEmpty) {
      resultat = resultat
          .where((c) => c.nom.toLowerCase().contains(recherche))
          .toList();
    }

    // Filtrer par tag spécifique
    if (filtre != 'Tous') {
      final slugsAutorises = _mappingFiltres[filtre] ?? [];
      resultat = resultat.where((c) => slugsAutorises.contains(c.slug)).toList();
    }

    return resultat;
  });
});
