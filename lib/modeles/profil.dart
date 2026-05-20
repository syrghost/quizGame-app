/// Modèle représentant le profil utilisateur
class Profil {
  final String id;
  final String pseudo;
  final int niveau;
  final int totalXp;
  final int serieCourante;
  final DateTime? dernierJeu;
  final int totalQuizzes;
  final int totalCorrectes;

  const Profil({
    required this.id,
    required this.pseudo,
    required this.niveau,
    required this.totalXp,
    required this.serieCourante,
    this.dernierJeu,
    required this.totalQuizzes,
    required this.totalCorrectes,
  });

  factory Profil.fromJson(Map<String, dynamic> json) {
    return Profil(
      id: json['id'] as String,
      pseudo: json['username'] as String? ?? '',
      niveau: json['level'] as int? ?? 1,
      totalXp: json['total_xp'] as int? ?? 0,
      serieCourante: json['current_streak'] as int? ?? 0,
      dernierJeu: json['last_played_at'] != null
          ? DateTime.tryParse(json['last_played_at'] as String)
          : null,
      totalQuizzes: json['total_quizzes'] as int? ?? 0,
      totalCorrectes: json['total_correct'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': pseudo,
      'level': niveau,
      'total_xp': totalXp,
      'current_streak': serieCourante,
      'last_played_at': dernierJeu?.toIso8601String(),
      'total_quizzes': totalQuizzes,
      'total_correct': totalCorrectes,
    };
  }

  /// Pourcentage de bonnes réponses
  double get pourcentageReussite =>
      totalQuizzes > 0 ? (totalCorrectes / totalQuizzes) * 100 : 0;

  /// Profil vide par défaut
  static Profil vide(String id) => Profil(
        id: id,
        pseudo: '',
        niveau: 1,
        totalXp: 0,
        serieCourante: 0,
        totalQuizzes: 0,
        totalCorrectes: 0,
      );

  Profil copierAvec({
    String? pseudo,
    int? niveau,
    int? totalXp,
    int? serieCourante,
    DateTime? dernierJeu,
    int? totalQuizzes,
    int? totalCorrectes,
  }) {
    return Profil(
      id: id,
      pseudo: pseudo ?? this.pseudo,
      niveau: niveau ?? this.niveau,
      totalXp: totalXp ?? this.totalXp,
      serieCourante: serieCourante ?? this.serieCourante,
      dernierJeu: dernierJeu ?? this.dernierJeu,
      totalQuizzes: totalQuizzes ?? this.totalQuizzes,
      totalCorrectes: totalCorrectes ?? this.totalCorrectes,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Profil && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
