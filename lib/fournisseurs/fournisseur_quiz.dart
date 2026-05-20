import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../modeles/question.dart';
import '../modeles/session_quiz.dart';
import '../services/service_questions.dart';
import 'fournisseur_auth.dart';

/// Instance du service questions
final serviceQuestionsProvider = Provider<ServiceQuestions>((ref) {
  return ServiceQuestions();
});

/// Résultat d'un quiz terminé
class ResultatQuiz {
  final int correct;
  final int total;
  final int xpGagne;
  final double tempsMoyen;

  const ResultatQuiz({
    required this.correct,
    required this.total,
    required this.xpGagne,
    required this.tempsMoyen,
  });

  double get pourcentage => total > 0 ? (correct / total) * 100 : 0;
}

/// État du quiz en cours
class EtatQuiz {
  final List<Question> questions;
  final int indexCourant;
  final String? reponseSelectionnee;
  final Map<int, String> reponses;
  final int score;
  final int tempsTotal;
  final int xpTotal;
  final bool estTermine;
  final bool chargement;
  final String? erreur;

  const EtatQuiz({
    this.questions = const [],
    this.indexCourant = 0,
    this.reponseSelectionnee,
    this.reponses = const {},
    this.score = 0,
    this.tempsTotal = 0,
    this.xpTotal = 0,
    this.estTermine = false,
    this.chargement = false,
    this.erreur,
  });

  /// Question actuelle
  Question? get questionCourante =>
      questions.isNotEmpty && indexCourant < questions.length
          ? questions[indexCourant]
          : null;

  /// Nombre total de questions
  int get totalQuestions => questions.length;

  /// Progression (0.0 à 1.0)
  double get progression =>
      totalQuestions > 0 ? (indexCourant + 1) / totalQuestions : 0;

  /// Vérifie si c'est la dernière question
  bool get estDerniereQuestion => indexCourant >= totalQuestions - 1;

  /// Vérifie si une réponse a été sélectionnée
  bool get aRepondu => reponseSelectionnee != null;

  /// Copie avec modifications
  EtatQuiz copierAvec({
    List<Question>? questions,
    int? indexCourant,
    String? reponseSelectionnee,
    bool effacerReponse = false,
    Map<int, String>? reponses,
    int? score,
    int? tempsTotal,
    int? xpTotal,
    bool? estTermine,
    bool? chargement,
    String? erreur,
    bool effacerErreur = false,
  }) {
    return EtatQuiz(
      questions: questions ?? this.questions,
      indexCourant: indexCourant ?? this.indexCourant,
      reponseSelectionnee:
          effacerReponse ? null : (reponseSelectionnee ?? this.reponseSelectionnee),
      reponses: reponses ?? this.reponses,
      score: score ?? this.score,
      tempsTotal: tempsTotal ?? this.tempsTotal,
      xpTotal: xpTotal ?? this.xpTotal,
      estTermine: estTermine ?? this.estTermine,
      chargement: chargement ?? this.chargement,
      erreur: effacerErreur ? null : (erreur ?? this.erreur),
    );
  }
}

/// Notifier gérant la logique du quiz
class QuizNotifier extends StateNotifier<EtatQuiz> {
  final ServiceQuestions _serviceQuestions;
  String _categorieId = '';
  String _difficulte = '';

  QuizNotifier(this._serviceQuestions) : super(const EtatQuiz());

  /// Charge les questions pour une catégorie et une difficulté
  Future<void> charger(String categoryId, String difficulty) async {
    _categorieId = categoryId;
    _difficulte = difficulty;

    state = state.copierAvec(chargement: true, effacerErreur: true);

    try {
      final questions = await _serviceQuestions.chargerQuestions(
        categoryId,
        difficulty,
      );

      if (questions.isEmpty) {
        state = state.copierAvec(
          chargement: false,
          erreur: 'Aucune question trouvée pour cette catégorie.',
        );
        return;
      }

      state = EtatQuiz(questions: questions);
    } catch (e) {
      state = state.copierAvec(
        chargement: false,
        erreur: 'Erreur lors du chargement des questions : $e',
      );
    }
  }

  /// Sélectionne une réponse et calcule l'XP
  void selectionnerReponse(String lettre, int secondes) {
    if (state.aRepondu) return;

    final question = state.questionCourante;
    if (question == null) return;

    final estCorrecte = question.estCorrect(lettre);
    final xpGagne = _serviceQuestions.calculerXP(
      estCorrecte,
      secondes,
      _difficulte,
    );

    final nouvellesReponses = Map<int, String>.from(state.reponses);
    nouvellesReponses[state.indexCourant] = lettre;

    state = state.copierAvec(
      reponseSelectionnee: lettre,
      reponses: nouvellesReponses,
      score: estCorrecte ? state.score + 1 : state.score,
      tempsTotal: state.tempsTotal + secondes,
      xpTotal: state.xpTotal + xpGagne,
    );
  }

  /// Passe à la question suivante
  void questionSuivante() {
    if (state.estDerniereQuestion) {
      state = state.copierAvec(estTermine: true);
      return;
    }

    state = state.copierAvec(
      indexCourant: state.indexCourant + 1,
      effacerReponse: true,
    );
  }

  /// Termine le quiz et retourne les résultats
  ResultatQuiz terminer() {
    state = state.copierAvec(estTermine: true);

    final tempsMoyen = state.totalQuestions > 0
        ? state.tempsTotal / state.totalQuestions
        : 0.0;

    return ResultatQuiz(
      correct: state.score,
      total: state.totalQuestions,
      xpGagne: state.xpTotal,
      tempsMoyen: tempsMoyen,
    );
  }

  /// Sauvegarde la session dans Supabase
  Future<void> sauvegarderSession(String userId) async {
    final session = SessionQuiz(
      id: '', // Auto-généré par Supabase
      utilisateurId: userId,
      categorieId: _categorieId,
      difficulte: _difficulte,
      reponsesCorrectes: state.score,
      totalQuestions: state.totalQuestions,
      tempsEcouleSecondes: state.tempsTotal,
      xpGagne: state.xpTotal,
      completeLe: DateTime.now(),
    );

    await _serviceQuestions.sauvegarderSession(session);
  }

  /// Réinitialise complètement le quiz
  void reinitialiser() {
    _categorieId = '';
    _difficulte = '';
    state = const EtatQuiz();
  }

  /// Getters utilitaires
  String get categorieId => _categorieId;
  String get difficulte => _difficulte;
}

/// Provider principal du quiz
final quizProvider = StateNotifierProvider<QuizNotifier, EtatQuiz>((ref) {
  final service = ref.watch(serviceQuestionsProvider);
  return QuizNotifier(service);
});

/// Provider du résultat du quiz (utilisé sur l'écran des résultats)
final resultatQuizProvider = Provider<ResultatQuiz?>((ref) {
  final etat = ref.watch(quizProvider);
  if (!etat.estTermine) return null;

  final tempsMoyen = etat.totalQuestions > 0
      ? etat.tempsTotal / etat.totalQuestions
      : 0.0;

  return ResultatQuiz(
    correct: etat.score,
    total: etat.totalQuestions,
    xpGagne: etat.xpTotal,
    tempsMoyen: tempsMoyen,
  );
});

/// Provider pour l'historique complet des sessions de l'utilisateur
final historiqueSessionsProvider = FutureProvider<List<SessionQuiz>>((ref) async {
  final utilisateur = ref.watch(utilisateurConnecteProvider);
  if (utilisateur == null) return [];

  final service = ref.read(serviceQuestionsProvider);
  return service.getHistorique(utilisateur.id, limite: 100);
});
