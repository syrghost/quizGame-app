import 'package:supabase_flutter/supabase_flutter.dart';
import '../noyau/supabase_config.dart';

/// Service d'authentification via Supabase Auth
class ServiceAuth {
  final SupabaseClient _client = SupabaseConfig.client;

  /// Connexion par OTP email (magic link)
  Future<void> signInWithEmail(String email) async {
    await _client.auth.signInWithOtp(email: email);
  }

  /// Connexion simplifiée par pseudo (crée un compte email fictif)
  Future<void> signInSimple(String pseudo) async {
    final cleanName = pseudo.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
    final email = '${cleanName.isEmpty ? 'user' : cleanName}@devquiz.local';
    const password = 'DevQuizPassword123!';
    try {
      await _client.auth.signInWithPassword(email: email, password: password);
    } catch (e) {
      // S'il n'existe pas, on le crée
      await _client.auth.signUp(email: email, password: password);
    }
  }

  /// Déconnexion
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  /// Récupère l'utilisateur actuellement connecté
  User? getCurrentUser() {
    return _client.auth.currentUser;
  }

  /// Stream des changements d'état d'authentification
  Stream<AuthState> get authStream {
    return _client.auth.onAuthStateChange;
  }

  /// Vérifie si un utilisateur est connecté
  bool get estConnecte => _client.auth.currentUser != null;

  /// Récupère l'ID de l'utilisateur courant
  String? get utilisateurId => _client.auth.currentUser?.id;
}
