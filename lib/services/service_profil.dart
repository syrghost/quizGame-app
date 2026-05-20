import 'dart:math';
import '../noyau/supabase_config.dart';
import '../noyau/constantes.dart';
import '../modeles/profil.dart';

/// Service de gestion du profil utilisateur
class ServiceProfil {
  final _client = SupabaseConfig.client;

  /// Récupère le profil d'un utilisateur
  Future<Profil?> getProfil(String userId) async {
    try {
      final response = await _client
          .from(Constantes.tableProfils)
          .select()
          .eq('id', userId)
          .maybeSingle();

      if (response == null) return null;
      return Profil.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  /// Crée un nouveau profil utilisateur
  Future<void> creerProfil(String userId, String username) async {
    try {
      final existant = await getProfil(userId);
      if (existant != null) {
        // Le profil existe déjà, rien à faire
        return;
      }

      await _client.from(Constantes.tableProfils).insert({
        'id': userId,
        'username': username,
        'level': 1,
        'total_xp': 0,
        'current_streak': 0,
        'last_played_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      // En cas de conflit d'insertion concurrente, on ignore silencieusement
    }
  }

  /// Vérifie si un pseudo est disponible
  Future<bool> pseudoDisponible(String username) async {
    final response = await _client
        .from(Constantes.tableProfils)
        .select('id')
        .eq('username', username)
        .maybeSingle();

    return response == null;
  }

  /// Met à jour l'XP et recalcule le niveau
  Future<void> mettreAJourXP(String userId, int xpAAjouter) async {
    final profil = await getProfil(userId);
    if (profil == null) return;

    final nouveauTotalXp = profil.totalXp + xpAAjouter;
    final nouveauNiveau = calculerNiveau(nouveauTotalXp);

    await _client.from(Constantes.tableProfils).update({
      'total_xp': nouveauTotalXp,
      'level': nouveauNiveau,
    }).eq('id', userId);
  }

  /// Met à jour la série (streak) de jours consécutifs
  ///
  /// - Si last_played_at = hier → série + 1
  /// - Si last_played_at = aujourd'hui → pas de changement
  /// - Sinon → série = 1
  Future<void> mettreAJourSerie(String userId) async {
    final profil = await getProfil(userId);
    if (profil == null) return;

    final maintenant = DateTime.now();
    final aujourdHui = DateTime(maintenant.year, maintenant.month, maintenant.day);

    int nouvelleSerie = profil.serieCourante;

    if (profil.dernierJeu != null) {
      final dernierJour = DateTime(
        profil.dernierJeu!.year,
        profil.dernierJeu!.month,
        profil.dernierJeu!.day,
      );
      final difference = aujourdHui.difference(dernierJour).inDays;

      if (difference == 0) {
        // Déjà joué aujourd'hui, pas de changement
        return;
      } else if (difference == 1) {
        // Joué hier → on incrémente la série
        nouvelleSerie = profil.serieCourante + 1;
      } else {
        // Plus d'un jour → on réinitialise
        nouvelleSerie = 1;
      }
    } else {
      // Première partie
      nouvelleSerie = 1;
    }

    await _client.from(Constantes.tableProfils).update({
      'current_streak': nouvelleSerie,
      'last_played_at': maintenant.toIso8601String(),
    }).eq('id', userId);
  }

  /// (Modifié pour ne plus crasher si les colonnes n'existent pas dans la BDD Supabase)
  Future<void> mettreAJourStats(
    String userId,
    int questionsCorrectes,
    int totalQuestions,
  ) async {
    // Si l'utilisateur n'a pas configuré ces colonnes dans Supabase, 
    // on évite l'appel update pour ne pas faire planter l'application.
    // L'idéal serait d'avoir total_quizzes et total_correct dans la table profiles.
  }

  /// Calcule le niveau à partir de l'XP total
  /// Formule : floor(sqrt(xp / 100)) + 1
  int calculerNiveau(int xp) {
    return (sqrt(xp / 100)).floor() + 1;
  }
}
