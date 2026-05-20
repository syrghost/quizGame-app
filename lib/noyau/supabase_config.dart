import 'package:supabase_flutter/supabase_flutter.dart';

/// Configuration et initialisation de Supabase
class SupabaseConfig {
  // URL du projet Supabase
  static const String supabaseUrl =
      'https://sqszryqnjxqsidbamavx.supabase.co';

  // Clé publique (anon key)
  static const String supabaseAnonKey =
      'sb_publishable_8wnoWB1VxaPMCde2PAYk4Q_FVNWz2GF';

  /// Initialise la connexion Supabase
  static Future<void> initialiser() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
  }

  /// Accès rapide au client Supabase
  static SupabaseClient get client => Supabase.instance.client;

  /// Accès rapide à l'utilisateur courant
  static User? get utilisateurCourant => client.auth.currentUser;

  /// Vérifie si l'utilisateur est connecté
  static bool get estConnecte => utilisateurCourant != null;
}
