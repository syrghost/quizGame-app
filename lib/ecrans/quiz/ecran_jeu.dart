import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../fournisseurs/fournisseur_quiz.dart';
import '../../fournisseurs/fournisseur_utilisateur.dart';
import '../../fournisseurs/fournisseur_categories.dart';
import '../../fournisseurs/fournisseur_auth.dart';
import '../../composants/communs/bloc_code.dart';
import '../../noyau/theme.dart';

class EcranJeu extends ConsumerStatefulWidget {
  final String categorieId;
  final String difficulty;

  const EcranJeu({
    super.key,
    required this.categorieId,
    required this.difficulty,
  });

  @override
  ConsumerState<EcranJeu> createState() => _EcranJeuState();
}

class _EcranJeuState extends ConsumerState<EcranJeu> {
  DateTime _debutQuestion = DateTime.now();
  bool _sauvegardeEnCours = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(quizProvider.notifier).charger(widget.categorieId, widget.difficulty);
      _debutQuestion = DateTime.now();
    });
  }

  void _selectionner(String lettre) {
    final etat = ref.read(quizProvider);
    if (etat.aRepondu || _sauvegardeEnCours) return;

    final secondesEcoulees = DateTime.now().difference(_debutQuestion).inSeconds;
    ref.read(quizProvider.notifier).selectionnerReponse(lettre, secondesEcoulees);
  }

  Future<void> _questionSuivante() async {
    final etat = ref.read(quizProvider);
    if (etat.estDerniereQuestion) {
      setState(() => _sauvegardeEnCours = true);

      final resultat = ref.read(quizProvider.notifier).terminer();
      final utilisateurId = ref.read(utilisateurConnecteProvider)?.id;

      if (utilisateurId != null) {
        await ref.read(quizProvider.notifier).sauvegarderSession(utilisateurId);
        await ajouterXP(ref, resultat.xpGagne);
        await mettreAJourStatsQuiz(ref, resultat.correct, resultat.total);
        ref.invalidate(toutesProgressionsProvider);
        ref.invalidate(progressionProvider(widget.categorieId));
        ref.invalidate(historiqueSessionsProvider);
      }

      if (mounted) {
        context.pushReplacement('/quiz/resultats', extra: {
          'correct': resultat.correct,
          'total': resultat.total,
          'xpGagne': resultat.xpGagne,
          'tempsMoyen': resultat.tempsMoyen,
        });
      }
    } else {
      ref.read(quizProvider.notifier).questionSuivante();
      _debutQuestion = DateTime.now();
    }
  }

  @override
  Widget build(BuildContext context) {
    final etat = ref.watch(quizProvider);

    if (etat.chargement) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (etat.erreur != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(etat.erreur!, style: const TextStyle(color: CouleursApp.erreur)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.pop(),
                child: const Text('Retour'),
              ),
            ],
          ),
        ),
      );
    }

    final question = etat.questionCourante;
    if (question == null) {
      return const Scaffold(body: Center(child: Text('Aucune question')));
    }

    // Récupérer le nom de la catégorie
    final categoriesAsync = ref.watch(categoriesProvider);
    final nomCategorie = categoriesAsync.maybeWhen(
      data: (cats) {
        final found = cats.where((c) => c.id == widget.categorieId).toList();
        return found.isNotEmpty ? found.first.nom : 'Quiz';
      },
      orElse: () => 'Quiz',
    );

    return Scaffold(
      backgroundColor: CouleursApp.fond,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: CouleursApp.texte, size: 20),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // EN-TÊTE QUIZ (Titre + Score)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  nomCategorie,
                                  style: GoogleFonts.sora(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: CouleursApp.texte,
                                    height: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Question ${etat.indexCourant + 1} sur ${etat.totalQuestions}',
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    color: CouleursApp.texteSec,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'SCORE',
                                style: GoogleFonts.inter(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: CouleursApp.texteSec,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${etat.xpTotal}',
                                style: GoogleFonts.sora(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: CouleursApp.primaire,
                                  height: 1.1,
                                ),
                              ),
                              Text(
                                'XP',
                                style: GoogleFonts.sora(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: CouleursApp.primaire,
                                  height: 1.0,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      // BARRE DE PROGRESSION
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(100),
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(
                              begin: 0,
                              end: etat.totalQuestions > 0
                                  ? (etat.indexCourant + 1) / etat.totalQuestions
                                  : 0,
                            ),
                            duration: const Duration(milliseconds: 300),
                            builder: (context, value, child) {
                              return LinearProgressIndicator(
                                value: value,
                                backgroundColor: const Color(0xFFE2E8F0),
                                color: CouleursApp.primaire,
                                minHeight: 8,
                              );
                            },
                          ),
                        ),
                      ),

                      // CARD QUESTION
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.02),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              question.question,
                              style: GoogleFonts.sora(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                height: 1.4,
                                color: CouleursApp.texte,
                              ),
                            ),
                            if (question.aCode) ...[
                              const SizedBox(height: 16),
                              BlocCode(
                                code: question.extraitCode!,
                                estSombre: false, // Thème clair exactement comme l'image !
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // 4 OPTIONS
                      ...[
                        {'lettre': 'A', 'texte': question.optionA},
                        {'lettre': 'B', 'texte': question.optionB},
                        {'lettre': 'C', 'texte': question.optionC},
                        {'lettre': 'D', 'texte': question.optionD},
                      ].map((opt) =>
                          _buildOption(opt['lettre']!, opt['texte']!, etat, question)),

                      // EXPLICATION
                      if (etat.aRepondu && question.explication.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        AnimatedOpacity(
                          opacity: 1.0,
                          duration: const Duration(milliseconds: 300),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: etat.reponseSelectionnee == question.reponseCorrecte
                                  ? const Color(0xFFECFDF5)
                                  : const Color(0xFFFEF2F2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  etat.reponseSelectionnee == question.reponseCorrecte
                                      ? '✓ Bonne réponse !'
                                      : '✗ Mauvaise réponse',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: etat.reponseSelectionnee == question.reponseCorrecte
                                        ? CouleursApp.succes
                                        : CouleursApp.erreur,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  question.explication,
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    color: const Color(0xFF334155),
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                // BOUTON SUIVANT FLOATING PILL
                if (etat.aRepondu)
                  Positioned(
                    bottom: 24,
                    right: 24,
                    child: AnimatedOpacity(
                      opacity: 1.0,
                      duration: const Duration(milliseconds: 300),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: CouleursApp.primaire.withValues(alpha: 0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: _sauvegardeEnCours ? null : _questionSuivante,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: CouleursApp.primaire,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            elevation: 0,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                etat.estDerniereQuestion ? 'Terminer' : 'Suivant',
                                style: GoogleFonts.sora(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.arrow_forward_rounded, size: 18),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOption(String lettre, String texte, EtatQuiz etat, dynamic question) {
    final estSelectionne = etat.reponseSelectionnee == lettre;
    final estCorrect = lettre == question.reponseCorrecte;

    // Logique d'affichage des couleurs
    Color bordure = const Color(0xFFE2E8F0);
    Color fond = Colors.white;
    Color rondBordure = const Color(0xFFE2E8F0);
    Color rondFond = Colors.white;
    Color rondTexte = const Color(0xFF64748B);

    if (etat.aRepondu) {
      if (estCorrect) {
        bordure = CouleursApp.primaire;
        fond = const Color(0xFFEFF6FF);
        rondFond = CouleursApp.primaire;
        rondBordure = CouleursApp.primaire;
        rondTexte = Colors.white;
      } else if (estSelectionne) {
        bordure = CouleursApp.erreur;
        fond = const Color(0xFFFEF2F2);
        rondFond = CouleursApp.erreur;
        rondBordure = CouleursApp.erreur;
        rondTexte = Colors.white;
      } else {
        // Option non sélectionnée et non correcte
        rondTexte = const Color(0xFF94A3B8);
      }
    }

    final double opacite = etat.aRepondu && !estCorrect && !estSelectionne ? 0.5 : 1.0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: GestureDetector(
        onTap: () => _selectionner(lettre),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: opacite,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: fond,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: bordure, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.01),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: rondFond,
                    shape: BoxShape.circle,
                    border: Border.all(color: rondBordure, width: 1.5),
                  ),
                  child: Center(
                    child: Text(
                      lettre,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: rondTexte,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    texte,
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                ),
                if (etat.aRepondu && estCorrect)
                  const Icon(Icons.check_circle_rounded, color: CouleursApp.primaire, size: 24),
                if (etat.aRepondu && estSelectionne && !estCorrect)
                  const Icon(Icons.cancel_rounded, color: CouleursApp.erreur, size: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
