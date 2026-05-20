/// Modèle représentant une session de quiz terminée
class SessionQuiz {
  final String id;
  final String utilisateurId;
  final String categorieId;
  final String difficulte;
  final int reponsesCorrectes;
  final int totalQuestions;
  final int tempsEcouleSecondes;
  final int xpGagne;
  final DateTime? completeLe;

  const SessionQuiz({
    required this.id,
    required this.utilisateurId,
    required this.categorieId,
    required this.difficulte,
    required this.reponsesCorrectes,
    required this.totalQuestions,
    required this.tempsEcouleSecondes,
    required this.xpGagne,
    this.completeLe,
  });

  factory SessionQuiz.fromJson(Map<String, dynamic> json) {
    return SessionQuiz(
      id: json['id'] as String,
      utilisateurId: json['user_id'] as String,
      categorieId: json['category_id'] as String,
      difficulte: json['difficulty'] as String,
      reponsesCorrectes: json['correct_answers'] as int? ?? 0,
      totalQuestions: json['total_questions'] as int? ?? 0,
      tempsEcouleSecondes: json['time_elapsed_seconds'] as int? ?? 0,
      xpGagne: json['xp_earned'] as int? ?? 0,
      completeLe: json['completed_at'] != null
          ? DateTime.tryParse(json['completed_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': utilisateurId,
      'category_id': categorieId,
      'difficulty': difficulte,
      'correct_answers': reponsesCorrectes,
      'total_questions': totalQuestions,
      'time_elapsed_seconds': tempsEcouleSecondes,
      'xp_earned': xpGagne,
      'completed_at': completeLe?.toIso8601String(),
    };
  }

  /// Score en pourcentage
  double get score => totalQuestions > 0
      ? (reponsesCorrectes / totalQuestions) * 100
      : 0;

  /// Durée formatée (mm:ss)
  String get dureeFormatee {
    final minutes = tempsEcouleSecondes ~/ 60;
    final secondes = tempsEcouleSecondes % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secondes.toString().padLeft(2, '0')}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SessionQuiz &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
