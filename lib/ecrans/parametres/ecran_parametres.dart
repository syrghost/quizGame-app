import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../fournisseurs/fournisseur_auth.dart';
import '../../fournisseurs/fournisseur_utilisateur.dart';
import '../../composants/communs/carte.dart';
import '../../noyau/theme.dart';

class EcranParametres extends ConsumerStatefulWidget {
  const EcranParametres({super.key});

  @override
  ConsumerState<EcranParametres> createState() => _EcranParametresState();
}

class _EcranParametresState extends ConsumerState<EcranParametres> {
  bool _notifications = true;
  bool _son = true;

  @override
  void initState() {
    super.initState();
    _chargerPreferences();
  }

  Future<void> _chargerPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notifications = prefs.getBool('notifications') ?? true;
      _son = prefs.getBool('son') ?? true;
    });
  }

  Future<void> _changerNotification(bool valeur) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications', valeur);
    setState(() => _notifications = valeur);
  }

  Future<void> _changerSon(bool valeur) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('son', valeur);
    setState(() => _son = valeur);
  }

  void _modifierPseudo() {
    // Dialogue basique pour simuler la modification
    showDialog(
      context: context,
      builder: (context) {
        final ctrl = TextEditingController();
        return AlertDialog(
          title: const Text('Modifier le pseudo'),
          content: TextField(
            controller: ctrl,
            decoration: const InputDecoration(hintText: 'Nouveau pseudo'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Fonctionnalité en cours de développement')),
                );
              },
              child: const Text('Enregistrer'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final profilAsync = ref.watch(profilProvider);

    return Scaffold(
      backgroundColor: CouleursApp.fond,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Paramètres',
                style: GoogleFonts.sora(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: CouleursApp.texte,
                ),
              ),
              const SizedBox(height: 24),

              // SECTION PROFIL
              profilAsync.when(
                data: (profil) {
                  if (profil == null) return const SizedBox.shrink();
                  final initiales = profil.pseudo.length >= 2
                      ? profil.pseudo.substring(0, 2).toUpperCase()
                      : profil.pseudo.toUpperCase();

                  return AppCarte(
                    enfant: Row(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: CouleursApp.primaire,
                          child: Text(
                            initiales,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                profil.pseudo,
                                style: GoogleFonts.sora(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: CouleursApp.texte,
                                ),
                              ),
                              Text(
                                'Niveau ${profil.niveau}',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: CouleursApp.texteSec,
                                ),
                              ),
                              Text(
                                '${profil.totalXp} XP',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: CouleursApp.primaire,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: _modifierPseudo,
                          child: Text(
                            'Modifier',
                            style: GoogleFonts.inter(
                              color: CouleursApp.primaire,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, s) => const SizedBox.shrink(),
              ),

              const SizedBox(height: 16),

              // SECTION PRÉFÉRENCES
              AppCarte(
                rembourrage: EdgeInsets.zero,
                enfant: Column(
                  children: [
                    SwitchListTile(
                      title: Text(
                        '🔔 Notifications de rappel',
                        style: GoogleFonts.inter(fontSize: 15, color: CouleursApp.texte),
                      ),
                      value: _notifications,
                      activeTrackColor: CouleursApp.primaire.withValues(alpha: 0.5),
                      activeThumbColor: CouleursApp.primaire,
                      onChanged: _changerNotification,
                    ),
                    const Divider(height: 1, color: CouleursApp.bordure),
                    SwitchListTile(
                      title: Text(
                        '🔊 Son et vibrations',
                        style: GoogleFonts.inter(fontSize: 15, color: CouleursApp.texte),
                      ),
                      value: _son,
                      activeTrackColor: CouleursApp.primaire.withValues(alpha: 0.5),
                      activeThumbColor: CouleursApp.primaire,
                      onChanged: _changerSon,
                    ),
                    const Divider(height: 1, color: CouleursApp.bordure),
                    ListTile(
                      title: Text(
                        '🌍 Langue',
                        style: GoogleFonts.inter(fontSize: 15, color: CouleursApp.texte),
                      ),
                      trailing: Text(
                        'Français',
                        style: GoogleFonts.inter(fontSize: 14, color: CouleursApp.texteSec),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // SECTION À PROPOS
              AppCarte(
                rembourrage: EdgeInsets.zero,
                enfant: Column(
                  children: [
                    ListTile(
                      title: Text('Version 1.0.0', style: GoogleFonts.inter(fontSize: 15, color: CouleursApp.texte)),
                      subtitle: Text('DevQuiz', style: GoogleFonts.inter(fontSize: 13, color: CouleursApp.texteSec)),
                    ),
                    const Divider(height: 1, color: CouleursApp.bordure),
                    ListTile(
                      title: Text('Fait avec ❤️ pour les développeurs', style: GoogleFonts.inter(fontSize: 15, color: CouleursApp.texte)),
                    ),
                    const Divider(height: 1, color: CouleursApp.bordure),
                    ListTile(
                      title: Text('Politique de confidentialité', style: GoogleFonts.inter(fontSize: 15, color: CouleursApp.texte)),
                      trailing: const Icon(Icons.chevron_right, color: CouleursApp.texteSec),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // BOUTON DÉCONNEXION
              SizedBox(
                width: double.infinity,
                height: 56,
                child: OutlinedButton(
                  onPressed: () async {
                    await ref.read(serviceAuthProvider).signOut();
                    if (context.mounted) {
                      context.go('/connexion');
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: CouleursApp.erreur,
                    side: const BorderSide(color: CouleursApp.erreur, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: const Text('Se déconnecter'),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
