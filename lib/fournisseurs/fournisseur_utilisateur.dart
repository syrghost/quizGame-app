import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../modeles/profil.dart';
import '../services/service_profil.dart';
import 'fournisseur_auth.dart';

/// Instance du service profil
final serviceProfilProvider = Provider<ServiceProfil>((ref) {
  return ServiceProfil();
});

/// Profil de l'utilisateur connecté
///
/// Se rafraîchit automatiquement quand l'utilisateur change.
final profilProvider = FutureProvider<Profil?>((ref) async {
  final utilisateur = ref.watch(utilisateurConnecteProvider);
  if (utilisateur == null) return null;

  final service = ref.read(serviceProfilProvider);
  return service.getProfil(utilisateur.id);
});

/// Crée un nouveau profil pour l'utilisateur connecté
Future<void> creerProfilUtilisateur(
  WidgetRef ref,
  String username,
) async {
  final utilisateur = ref.read(utilisateurConnecteProvider);
  if (utilisateur == null) return;

  final service = ref.read(serviceProfilProvider);
  await service.creerProfil(utilisateur.id, username);

  // Rafraîchir le profil après création
  ref.invalidate(profilProvider);
}

/// Vérifie si un pseudo est disponible
Future<bool> verifierPseudo(WidgetRef ref, String username) async {
  final service = ref.read(serviceProfilProvider);
  return service.pseudoDisponible(username);
}

/// Met à jour l'XP de l'utilisateur et rafraîchit le profil
Future<void> ajouterXP(WidgetRef ref, int xp) async {
  final utilisateur = ref.read(utilisateurConnecteProvider);
  if (utilisateur == null) return;

  final service = ref.read(serviceProfilProvider);
  await service.mettreAJourXP(utilisateur.id, xp);
  await service.mettreAJourSerie(utilisateur.id);

  // Rafraîchir le profil
  ref.invalidate(profilProvider);
}

/// Met à jour les stats après un quiz
Future<void> mettreAJourStatsQuiz(
  WidgetRef ref,
  int correctes,
  int total,
) async {
  final utilisateur = ref.read(utilisateurConnecteProvider);
  if (utilisateur == null) return;

  final service = ref.read(serviceProfilProvider);
  await service.mettreAJourStats(utilisateur.id, correctes, total);

  // Rafraîchir le profil
  ref.invalidate(profilProvider);
}
