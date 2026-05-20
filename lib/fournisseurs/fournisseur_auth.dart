import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/service_auth.dart';

/// Instance du service d'authentification
final serviceAuthProvider = Provider<ServiceAuth>((ref) {
  return ServiceAuth();
});

/// Stream des changements d'état d'authentification
final authStateProvider = StreamProvider<AuthState>((ref) {
  final service = ref.watch(serviceAuthProvider);
  return service.authStream;
});

/// Utilisateur actuellement connecté (null si déconnecté)
final utilisateurConnecteProvider = Provider<User?>((ref) {
  final service = ref.watch(serviceAuthProvider);
  // On écoute aussi le stream pour réagir aux changements
  ref.watch(authStateProvider);
  return service.getCurrentUser();
});

/// Indique si l'utilisateur est connecté
final estConnecteProvider = Provider<bool>((ref) {
  final utilisateur = ref.watch(utilisateurConnecteProvider);
  return utilisateur != null;
});
