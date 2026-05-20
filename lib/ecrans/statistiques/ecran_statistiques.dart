import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../fournisseurs/fournisseur_utilisateur.dart';
import '../../fournisseurs/fournisseur_categories.dart';
import '../../fournisseurs/fournisseur_quiz.dart';
import '../../composants/communs/barre_progression.dart';
import '../../composants/communs/squelette.dart';
import '../../noyau/theme.dart';

class EcranStatistiques extends ConsumerStatefulWidget {
  const EcranStatistiques({super.key});

  @override
  ConsumerState<EcranStatistiques> createState() => _EcranStatistiquesState();
}

class _EcranStatistiquesState extends ConsumerState<EcranStatistiques> {

  Color _resoudreCouleur(String hex) {
    try {
      final propre = hex.replaceAll('#', '');
      return Color(int.parse('FF$propre', radix: 16));
    } catch (_) {
      return CouleursApp.primaire;
    }
  }

  @override
  Widget build(BuildContext context) {
    final profilAsync = ref.watch(profilProvider);
    final progressionsAsync = ref.watch(toutesProgressionsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final historiqueAsync = ref.watch(historiqueSessionsProvider);

    // Calculer les statistiques globales à partir de l'historique réel
    final totalQuizzes = historiqueAsync.maybeWhen(
      data: (sessions) => sessions.length,
      orElse: () => 0,
    );

    final precisionMoy = historiqueAsync.maybeWhen(
      data: (sessions) {
        final totalQuestions = sessions.fold<int>(0, (sum, s) => sum + s.totalQuestions);
        final correctes = sessions.fold<int>(0, (sum, s) => sum + s.reponsesCorrectes);
        return totalQuestions > 0 ? (correctes / totalQuestions) * 100 : 0.0;
      },
      orElse: () => 0.0,
    );

    final serie = profilAsync.maybeWhen(
      data: (p) => p?.serieCourante ?? 0,
      orElse: () => 0,
    );

    final aJoueAuMoinsUnQuiz = totalQuizzes > 0;
    final serie3j = serie >= 3;
    final serie7j = serie >= 7;
    final maitrePython = historiqueAsync.maybeWhen(
      data: (sessions) => sessions.any((s) => s.categorieId.toLowerCase().contains('python') && s.score >= 100.0),
      orElse: () => false,
    );
    final precision90 = precisionMoy >= 90.0 && totalQuizzes > 0;

    return Scaffold(
      backgroundColor: CouleursApp.fond,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text(
                'Statistiques',
                style: GoogleFonts.sora(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Suivez votre progression et vos exploits.',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: const Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 24),

              // CARD NIVEAU GRADIENT PREMIUM
              profilAsync.when(
                data: (profil) {
                  if (profil == null) return const SizedBox.shrink();
                  return Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1D4ED8), Color(0xFF3B82F6)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF1D4ED8).withValues(alpha: 0.2),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        // Médaille d'or
                        Container(
                          width: 48,
                          height: 48,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFEF3C7),
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Text('🏆', style: TextStyle(fontSize: 24)),
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Niveau actuel
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'NIVEAU ACTUEL',
                              style: GoogleFonts.inter(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.white70,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Niveau ${profil.niveau}',
                              style: GoogleFonts.sora(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        // XP Capsule
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${profil.totalXp} XP',
                            style: GoogleFonts.sora(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
                loading: () => const Squelette(hauteur: 100, radius: 28),
                error: (e, s) => const SizedBox.shrink(),
              ),

              const SizedBox(height: 20),

              // GRILLE 2x2 STATS OUTLINED
              profilAsync.when(
                data: (profil) {
                  if (profil == null) return const SizedBox.shrink();
                  final precision = precisionMoy.toStringAsFixed(1);
                  return GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 1.35,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    children: [
                      _StatCard(
                        icone: Icons.library_books_rounded,
                        valeur: '$totalQuizzes',
                        label: 'Quiz totaux',
                      ),
                      _StatCard(
                        icone: Icons.check_circle_outline_rounded,
                        valeur: '$precision%',
                        label: 'Précision moy.',
                        valeurCouleur: const Color(0xFF059669),
                      ),
                      _StatCard(
                        icone: Icons.local_fire_department_rounded,
                        valeur: '${profil.serieCourante}',
                        label: 'Jours consécutifs',
                        valeurCouleur: const Color(0xFFD97706),
                      ),
                      _StatCard(
                        icone: Icons.insights_rounded,
                        valeur: profil.totalXp > 1000 ? 'Top 1%' : (profil.totalXp > 300 ? 'Top 10%' : 'Top 50%'),
                        label: 'Rang estimé',
                      ),
                    ],
                  );
                },
                loading: () => const SizedBox.shrink(),
                error: (e, s) => const SizedBox.shrink(),
              ),

              const SizedBox(height: 24),

              // SECTION Répartition des compétences
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.01),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Répartition des compétences',
                      style: GoogleFonts.sora(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 20),
                    progressionsAsync.when(
                      data: (progressions) {
                        if (progressions.isEmpty) {
                          return Text(
                            'Aucune progression pour l\'instant.',
                            style: GoogleFonts.inter(color: const Color(0xFF64748B)),
                          );
                        }
                        return categoriesAsync.when(
                          data: (cats) {
                            final progs = progressions.where((p) => p.pourcentageProgression > 0).toList();
                            if (progs.isEmpty) {
                              return Text(
                                'Aucune progression pour l\'instant.',
                                style: GoogleFonts.inter(color: const Color(0xFF64748B)),
                              );
                            }
                            return Column(
                              children: progs.map((prog) {
                                final cat = cats.firstWhere((c) => c.id == prog.categorieId, orElse: () => cats.first);
                                final pct = prog.pourcentageProgression;
                                final color = _resoudreCouleur(cat.couleur);
                                final isLast = prog == progs.last;
                                return Padding(
                                  padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            cat.nom,
                                            style: GoogleFonts.sora(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: const Color(0xFF0F172A),
                                            ),
                                          ),
                                          Text(
                                            '${pct.round()}%',
                                            style: GoogleFonts.inter(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              color: color,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      BarreProgression(
                                        progression: (pct / 100).clamp(0.0, 1.0),
                                        couleur: color,
                                        hauteur: 6,
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            );
                          },
                          loading: () => const Center(child: CircularProgressIndicator()),
                          error: (e, s) => const SizedBox.shrink(),
                        );
                      },
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (e, s) => const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // SECTION Activité
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.01),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Activité',
                          style: GoogleFonts.sora(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        // Sélecteur pill
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Cette semaine',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF475569),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    historiqueAsync.when(
                      data: (sessions) {
                        final maintenant = DateTime.now();
                        final aujourdHui = DateTime(maintenant.year, maintenant.month, maintenant.day);
                        
                        final activiteReelle = List<double>.filled(7, 0.0);
                        final joursSemaine = List<String>.filled(7, '');
                        final initialesJours = ['', 'L', 'M', 'M', 'J', 'V', 'S', 'D'];

                        for (int i = 0; i < 7; i++) {
                          final jourCible = aujourdHui.subtract(Duration(days: 6 - i));
                          joursSemaine[i] = initialesJours[jourCible.weekday];
                          
                          final sessionsDuJour = sessions.where((s) {
                            if (s.completeLe == null) return false;
                            final dateSession = DateTime(
                              s.completeLe!.year,
                              s.completeLe!.month,
                              s.completeLe!.day,
                            );
                            return dateSession.isAtSameMomentAs(jourCible);
                          });
                          activiteReelle[i] = sessionsDuJour.length.toDouble();
                        }

                        final maxActivite = activiteReelle.reduce((a, b) => a > b ? a : b);
                        final maxYValue = maxActivite > 5 ? maxActivite + 2 : 6.0;

                        return SizedBox(
                          height: 150,
                          child: BarChart(
                            BarChartData(
                              alignment: BarChartAlignment.spaceAround,
                              maxY: maxYValue,
                              barTouchData: BarTouchData(enabled: false),
                              titlesData: FlTitlesData(
                                show: true,
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    getTitlesWidget: (value, meta) {
                                      final index = value.toInt();
                                      if (index >= 0 && index < 7) {
                                        return Padding(
                                          padding: const EdgeInsets.only(top: 8.0),
                                          child: Text(
                                            joursSemaine[index],
                                            style: GoogleFonts.inter(
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              color: const Color(0xFF64748B),
                                            ),
                                          ),
                                        );
                                      }
                                      return const Text('');
                                    },
                                  ),
                                ),
                                leftTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                topTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                rightTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                              ),
                              gridData: const FlGridData(show: false),
                              borderData: FlBorderData(show: false),
                              barGroups: List.generate(7, (index) {
                                return _makeGroupData(index, activiteReelle[index]);
                              }),
                            ),
                          ),
                        );
                      },
                      loading: () => const SizedBox(
                        height: 150,
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      error: (e, s) => const SizedBox(
                        height: 150,
                        child: Center(child: Text('Erreur de chargement des statistiques réelles')),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // SECTION Succès
              Text(
                'Succès',
                style: GoogleFonts.sora(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 14),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 2.3,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                children: [
                  _SuccesCard(icone: '⭐', titre: 'Premier quiz', description: 'Terminer un quiz', estDebloque: aJoueAuMoinsUnQuiz),
                  _SuccesCard(icone: '🔥', titre: 'Série 3j', description: '3 jours de suite', estDebloque: serie3j),
                  _SuccesCard(icone: '🔥', titre: 'Série 7j', description: '7 jours de suite', estDebloque: serie7j),
                  _SuccesCard(icone: '🐍', titre: 'Maître Python', description: '100% en Python', estDebloque: maitrePython),
                  _SuccesCard(icone: '✓', titre: 'Précision 90%', description: 'Taux de réussite', estDebloque: precision90),
                ],
              ),
              
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  BarChartGroupData _makeGroupData(int x, double y) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: CouleursApp.primaire,
          width: 14,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(6),
            topRight: Radius.circular(6),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icone;
  final String valeur;
  final String label;
  final Color? valeurCouleur;

  const _StatCard({
    required this.icone,
    required this.valeur,
    required this.label,
    this.valeurCouleur,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.01),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icon Circle Soft Tinted
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: Color(0xFFF1F5F9), // Soft slate background
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(icone, color: const Color(0xFF475569), size: 18),
            ),
          ),
          const Spacer(),
          Text(
            valeur,
            style: GoogleFonts.sora(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: valeurCouleur ?? const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }
}

class _SuccesCard extends StatelessWidget {
  final String icone;
  final String titre;
  final String description;
  final bool estDebloque;

  const _SuccesCard({
    required this.icone,
    required this.titre,
    required this.description,
    required this.estDebloque,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: estDebloque ? 1.0 : 0.45,
      duration: const Duration(milliseconds: 300),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.01),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: estDebloque ? const Color(0xFFEFF6FF) : const Color(0xFFF1F5F9),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(icone, style: const TextStyle(fontSize: 18)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    titre,
                    style: GoogleFonts.sora(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF0F172A),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 1),
                  Text(
                    description,
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      color: const Color(0xFF64748B),
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
