import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'noyau/supabase_config.dart';
import 'noyau/theme.dart';
import 'noyau/routeur.dart';
import 'fournisseurs/fournisseur_auth.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialisation de Supabase
  await SupabaseConfig.initialiser();

  runApp(
    const ProviderScope(
      child: DevQuizApp(),
    ),
  );
}

/// Application principale DevQuiz
class DevQuizApp extends ConsumerWidget {
  const DevQuizApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routeur = ref.watch(routeurProvider);
    final authState = ref.watch(authStateProvider);

    return MaterialApp.router(
      title: 'DevQuiz',
      debugShowCheckedModeBanner: false,

      // Thème
      theme: ThemeApp.theme,

      // Navigation avec GoRouter
      routerConfig: routeur,

      // Locale française
      locale: const Locale('fr', 'FR'),

      // Écran de chargement pendant la vérification de la session
      builder: (context, child) {
        if (authState.isLoading) {
          return const Scaffold(
            backgroundColor: Colors.white,
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.code_rounded, size: 64, color: CouleursApp.primaire),
                  SizedBox(height: 24),
                  CircularProgressIndicator(
                    color: CouleursApp.primaire,
                    strokeWidth: 3,
                  ),
                ],
              ),
            ),
          );
        }
        return child!;
      },
    );
  }
}
