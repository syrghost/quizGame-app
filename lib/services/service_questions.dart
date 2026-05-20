import '../noyau/supabase_config.dart';
import '../noyau/constantes.dart';
import '../modeles/question.dart';
import '../modeles/session_quiz.dart';

/// Service de gestion des questions et des sessions de quiz
class ServiceQuestions {
  final _client = SupabaseConfig.client;

  /// Charge des questions depuis Supabase pour une catégorie et une difficulté
  ///
  /// Récupère jusqu'à 40 questions, les mélange aléatoirement,
  /// puis retourne les [nombre] premières (par défaut 10).
  Future<List<Question>> chargerQuestions(
    String categoryId,
    String difficulty, {
    int nombre = 10,
  }) async {
    final response = await _client
        .from(Constantes.tableQuestions)
        .select()
        .eq('category_id', categoryId)
        .eq('difficulty', difficulty)
        .limit(40);

    final questions = (response as List)
        .map((json) => Question.fromJson(json))
        .toList();

    // Mélange aléatoire
    questions.shuffle();

    // Retourne les N premières questions
    return questions.take(nombre).toList();
  }

  /// Calcule l'XP gagné pour une réponse
  ///
  /// - Si incorrect → 0 XP
  /// - Base : easy = 10, medium = 20, hard = 35
  /// - Bonus vitesse : < 10s → +5 XP, < 20s → +3 XP
  int calculerXP(bool correct, int secondes, String difficulty) {
    if (!correct) return 0;

    // XP de base selon la difficulté
    int xpBase;
    switch (difficulty) {
      case Constantes.difficulteFacile:
        xpBase = 10;
        break;
      case Constantes.difficulteMoyen:
        xpBase = 20;
        break;
      case Constantes.difficulteDifficile:
        xpBase = 35;
        break;
      default:
        xpBase = 10;
    }

    // Bonus de vitesse
    int bonus = 0;
    if (secondes < 10) {
      bonus = 5;
    } else if (secondes < 20) {
      bonus = 3;
    }

    return xpBase + bonus;
  }

  /// Sauvegarde une session de quiz terminée dans Supabase
  Future<void> sauvegarderSession(SessionQuiz session) async {
    await _client.from(Constantes.tableSessions).insert({
      'user_id': session.utilisateurId,
      'category_id': session.categorieId,
      'difficulty': session.difficulte,
      'correct_answers': session.reponsesCorrectes,
      'total_questions': session.totalQuestions,
      'time_elapsed_seconds': session.tempsEcouleSecondes,
      'xp_earned': session.xpGagne,
      'completed_at': session.completeLe?.toIso8601String() ??
          DateTime.now().toIso8601String(),
    });
  }

  /// Récupère l'historique des sessions d'un utilisateur
  Future<List<SessionQuiz>> getHistorique(String userId, {int limite = 20}) async {
    final response = await _client
        .from(Constantes.tableSessions)
        .select()
        .eq('user_id', userId)
        .order('completed_at', ascending: false)
        .limit(limite);

    return (response as List)
        .map((json) => SessionQuiz.fromJson(json))
        .toList();
  }
}
