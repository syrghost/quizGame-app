/// Modèle représentant une question de quiz
class Question {
  final String id;
  final String categorieId;
  final String difficulte;
  final String question;
  final String? extraitCode;
  final String? langageCode;
  final String optionA;
  final String optionB;
  final String optionC;
  final String optionD;
  final String reponseCorrecte;
  final String explication;
  final int recompenseXp;

  const Question({
    required this.id,
    required this.categorieId,
    required this.difficulte,
    required this.question,
    this.extraitCode,
    this.langageCode,
    required this.optionA,
    required this.optionB,
    required this.optionC,
    required this.optionD,
    required this.reponseCorrecte,
    required this.explication,
    required this.recompenseXp,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    final repInitiale = (json['correct_answer'] as String).trim().toUpperCase();
    String texteCorrect = json['option_a'] as String;
    if (repInitiale == 'B') {
      texteCorrect = json['option_b'] as String;
    } else if (repInitiale == 'C') {
      texteCorrect = json['option_c'] as String;
    } else if (repInitiale == 'D') {
      texteCorrect = json['option_d'] as String;
    }

    final optionsMelangees = [
      json['option_a'] as String,
      json['option_b'] as String,
      json['option_c'] as String,
      json['option_d'] as String,
    ]..shuffle();

    int nouvelIndex = optionsMelangees.indexOf(texteCorrect);
    if (nouvelIndex == -1) nouvelIndex = 0;
    
    final nouvelleLettre = ['A', 'B', 'C', 'D'][nouvelIndex];

    return Question(
      id: json['id'] as String,
      categorieId: json['category_id'] as String,
      difficulte: json['difficulty'] as String,
      question: json['question'] as String,
      extraitCode: json['code_snippet'] as String?,
      langageCode: json['code_language'] as String?,
      optionA: optionsMelangees[0],
      optionB: optionsMelangees[1],
      optionC: optionsMelangees[2],
      optionD: optionsMelangees[3],
      reponseCorrecte: nouvelleLettre,
      explication: json['explanation'] as String? ?? '',
      recompenseXp: json['xp_reward'] as int? ?? 10,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category_id': categorieId,
      'difficulty': difficulte,
      'question': question,
      'code_snippet': extraitCode,
      'code_language': langageCode,
      'option_a': optionA,
      'option_b': optionB,
      'option_c': optionC,
      'option_d': optionD,
      'correct_answer': reponseCorrecte,
      'explanation': explication,
      'xp_reward': recompenseXp,
    };
  }

  List<String> get options => [optionA, optionB, optionC, optionD];
  static const List<String> labels = ['A', 'B', 'C', 'D'];
  bool estCorrect(String reponse) => reponse == reponseCorrecte;
  bool get aCode => extraitCode != null && extraitCode!.isNotEmpty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Question && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
