import '../noyau/supabase_config.dart';
import '../noyau/constantes.dart';
import '../modeles/categorie.dart';
import '../modeles/progression.dart';

/// Service de gestion des catégories et de la progression
class ServiceCategories {
  final _client = SupabaseConfig.client;

  /// Récupère toutes les catégories
  Future<List<Categorie>> getCategories() async {
    final response = await _client
        .from(Constantes.tableCategories)
        .select()
        .order('name', ascending: true);

    return (response as List)
        .map((json) => Categorie.fromJson(json))
        .toList();
  }

  /// Récupère une catégorie par son ID
  Future<Categorie?> getCategorie(String id) async {
    try {
      final response = await _client
          .from(Constantes.tableCategories)
          .select()
          .eq('id', id)
          .maybeSingle();

      if (response == null) return null;
      return Categorie.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  /// Récupère la progression de l'utilisateur pour toutes les catégories
  Future<List<Progression>> getProgressionUtilisateur(String userId) async {
    final response = await _client
        .from(Constantes.tableProgression)
        .select()
        .eq('user_id', userId);

    return (response as List)
        .map((json) => Progression.fromJson(json))
        .toList();
  }

  /// Récupère la progression pour une catégorie spécifique
  Future<Progression?> getProgressionCategorie(
    String userId,
    String categoryId,
  ) async {
    try {
      final response = await _client
          .from(Constantes.tableProgression)
          .select()
          .eq('user_id', userId)
          .eq('category_id', categoryId)
          .maybeSingle();

      if (response == null) return null;
      return Progression.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  /// Met à jour la progression d'un utilisateur pour une catégorie
  ///
  /// Si aucune progression n'existe, en crée une nouvelle (upsert).
  Future<void> mettreAJourProgression(
    String userId,
    String categoryId,
    int correct,
    int total,
  ) async {
    final existante = await getProgressionCategorie(userId, categoryId);

    if (existante != null) {
      // Mise à jour de la progression existante
      final nouveauxRepondues = existante.questionsRepondues + total;
      final nouveauxCorrectes = existante.questionsCorrectes + correct;
      final nouveauPourcentage = nouveauxRepondues > 0
          ? (nouveauxCorrectes / nouveauxRepondues) * 100
          : 0.0;

      await _client.from(Constantes.tableProgression).update({
        'questions_answered': nouveauxRepondues,
        'questions_correct': nouveauxCorrectes,
        'progress_percent': nouveauPourcentage,
      }).eq('id', existante.id);
    } else {
      // Création d'une nouvelle entrée de progression
      final pourcentage = total > 0 ? (correct / total) * 100 : 0.0;

      await _client.from(Constantes.tableProgression).insert({
        'user_id': userId,
        'category_id': categoryId,
        'questions_answered': total,
        'questions_correct': correct,
        'progress_percent': pourcentage,
      });
    }
  }

  /// Calcule le niveau de badge selon le pourcentage de progression
  ///
  /// - < 30%  → "Débutant"
  /// - < 70%  → "Intermédiaire"
  /// - < 100% → "Avancé"
  /// - 100%   → "Expert"
  String calculerNiveauBadge(int progressPercent) {
    if (progressPercent >= 100) return 'Expert';
    if (progressPercent >= 70) return 'Avancé';
    if (progressPercent >= 30) return 'Intermédiaire';
    return 'Débutant';
  }
}
