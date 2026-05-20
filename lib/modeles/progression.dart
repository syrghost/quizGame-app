/// Modèle représentant la progression de l'utilisateur par catégorie
class Progression {
  final String id;
  final String utilisateurId;
  final String categorieId;
  final double pourcentageProgression;
  final int questionsRepondues;
  final int questionsCorrectes;

  const Progression({
    required this.id,
    required this.utilisateurId,
    required this.categorieId,
    required this.pourcentageProgression,
    required this.questionsRepondues,
    required this.questionsCorrectes,
  });

  factory Progression.fromJson(Map<String, dynamic> json) {
    return Progression(
      id: json['id'] as String,
      utilisateurId: json['user_id'] as String,
      categorieId: json['category_id'] as String,
      pourcentageProgression:
          (json['progress_percent'] as num?)?.toDouble() ?? 0.0,
      questionsRepondues: json['questions_answered'] as int? ?? 0,
      questionsCorrectes: json['questions_correct'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': utilisateurId,
      'category_id': categorieId,
      'progress_percent': pourcentageProgression,
      'questions_answered': questionsRepondues,
      'questions_correct': questionsCorrectes,
    };
  }

  /// Pourcentage de réussite
  double get tauxReussite => questionsRepondues > 0
      ? (questionsCorrectes / questionsRepondues) * 100
      : 0;

  Progression copierAvec({
    double? pourcentageProgression,
    int? questionsRepondues,
    int? questionsCorrectes,
  }) {
    return Progression(
      id: id,
      utilisateurId: utilisateurId,
      categorieId: categorieId,
      pourcentageProgression:
          pourcentageProgression ?? this.pourcentageProgression,
      questionsRepondues: questionsRepondues ?? this.questionsRepondues,
      questionsCorrectes: questionsCorrectes ?? this.questionsCorrectes,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Progression &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
