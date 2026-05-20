// Constantes globales de l'application DevQuiz

class Constantes {
  // ── XP par niveau de difficulté ──────────────────────────────
  static const int xpFacile = 10;
  static const int xpMoyen = 20;
  static const int xpDifficile = 30;

  /// Retourne l'XP pour une difficulté donnée
  static int xpPourDifficulte(String difficulte) {
    switch (difficulte) {
      case 'easy':
        return xpFacile;
      case 'medium':
        return xpMoyen;
      case 'hard':
        return xpDifficile;
      default:
        return xpFacile;
    }
  }

  // ── Niveaux ──────────────────────────────────────────────────
  /// XP nécessaire pour atteindre le niveau suivant
  static int xpPourNiveau(int niveau) => niveau * 100;

  /// Calcule le niveau à partir de l'XP total
  static int niveauDepuisXp(int totalXp) {
    int niveau = 1;
    int xpRestant = totalXp;
    while (xpRestant >= xpPourNiveau(niveau)) {
      xpRestant -= xpPourNiveau(niveau);
      niveau++;
    }
    return niveau;
  }

  /// Progression (0.0 à 1.0) vers le prochain niveau
  static double progressionNiveau(int totalXp) {
    int niveau = 1;
    int xpRestant = totalXp;
    while (xpRestant >= xpPourNiveau(niveau)) {
      xpRestant -= xpPourNiveau(niveau);
      niveau++;
    }
    return xpRestant / xpPourNiveau(niveau);
  }

  // ── Quiz ─────────────────────────────────────────────────────
  static const int questionsParQuiz = 10;
  static const int tempsParQuestionSecondes = 30;

  // ── Difficultés ──────────────────────────────────────────────
  static const String difficulteFacile = 'easy';
  static const String difficulteMoyen = 'medium';
  static const String difficulteDifficile = 'hard';

  static const List<String> difficultes = [
    difficulteFacile,
    difficulteMoyen,
    difficulteDifficile,
  ];

  /// Libellé en français pour chaque difficulté
  static String libelleDifficulte(String difficulte) {
    switch (difficulte) {
      case 'easy':
        return 'Facile';
      case 'medium':
        return 'Moyen';
      case 'hard':
        return 'Difficile';
      default:
        return difficulte;
    }
  }

  // ── Séries (streaks) ─────────────────────────────────────────
  static const int bonusSerieJours = 5; // XP bonus par jour de série

  // ── Tables Supabase ──────────────────────────────────────────
  static const String tableCategories = 'categories';
  static const String tableQuestions = 'questions';
  static const String tableProfils = 'profiles';
  static const String tableProgression = 'user_progress';
  static const String tableSessions = 'quiz_sessions';

  // ── Animations ───────────────────────────────────────────────
  static const Duration dureeAnimationCourte = Duration(milliseconds: 200);
  static const Duration dureeAnimationMoyenne = Duration(milliseconds: 400);
  static const Duration dureeAnimationLongue = Duration(milliseconds: 600);

  // ── Padding / Espacement ─────────────────────────────────────
  static const double paddingPage = 20.0;
  static const double rayonBordure = 16.0;
  static const double rayonBordurePetit = 12.0;
  static const double espacementCartes = 12.0;
}
