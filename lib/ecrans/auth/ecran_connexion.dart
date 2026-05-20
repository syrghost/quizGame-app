import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../composants/communs/bouton.dart';
import '../../composants/communs/entree_animee.dart';
import '../../fournisseurs/fournisseur_auth.dart';
import '../../fournisseurs/fournisseur_utilisateur.dart';
import '../../noyau/theme.dart';

/// Écran de connexion simplifié (Pseudo uniquement)
class EcranConnexion extends ConsumerStatefulWidget {
  const EcranConnexion({super.key});

  @override
  ConsumerState<EcranConnexion> createState() => _EcranConnexionState();
}

class _EcranConnexionState extends ConsumerState<EcranConnexion> {
  final _champPseudo = TextEditingController();
  final _focusPseudo = FocusNode();
  bool _chargement = false;
  String? _erreur;

  @override
  void dispose() {
    _champPseudo.dispose();
    _focusPseudo.dispose();
    super.dispose();
  }

  Future<void> _connexionSimple() async {
    final nom = _champPseudo.text.trim();
    if (nom.isEmpty) {
      setState(() => _erreur = 'Veuillez saisir votre pseudo.');
      return;
    }

    setState(() {
      _chargement = true;
      _erreur = null;
    });

    try {
      final service = ref.read(serviceAuthProvider);
      await service.signInSimple(nom);
      
      // Assurer que le profil est créé
      final userId = service.utilisateurId;
      if (userId != null) {
        await ref.read(serviceProfilProvider).creerProfil(userId, nom);
      }
      
      if (mounted) {
        context.go('/accueil');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _chargement = false;
          _erreur = 'Erreur lors de la connexion.';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur : $e'),
            backgroundColor: CouleursApp.erreur,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // ── Logo et Titre ─────────────────────────────
                EntreeAnimee(
                  delai: const Duration(milliseconds: 100),
                  enfant: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.asset(
                          'assets/images/logo.png',
                          width: 80,
                          height: 80,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: CouleursApp.primaire,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(Icons.code_rounded,
                                color: Colors.white, size: 40),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'DevQuiz',
                        style: GoogleFonts.sora(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: CouleursApp.primaire,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // ── Sous-titre ────────────────────────────────
                EntreeAnimee(
                  delai: const Duration(milliseconds: 250),
                  enfant: Text(
                    'Testez vos compétences de développeur',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      color: CouleursApp.texteSec,
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 40),

                // ── Champ Pseudo ──────────────────────────────
                EntreeAnimee(
                  delai: const Duration(milliseconds: 400),
                  enfant: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Votre Pseudo',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: CouleursApp.texte,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _champPseudo,
                        focusNode: _focusPseudo,
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _connexionSimple(),
                        style: GoogleFonts.inter(fontSize: 15, color: CouleursApp.texte),
                        decoration: InputDecoration(
                          hintText: 'Entrez votre nom',
                          hintStyle: GoogleFonts.inter(
                              fontSize: 15, color: CouleursApp.texteSec),
                          filled: true,
                          fillColor: CouleursApp.fond,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: CouleursApp.bordure),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: CouleursApp.bordure),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                                color: CouleursApp.primaire, width: 2),
                          ),
                          errorText: _erreur,
                          prefixIcon: const Icon(Icons.person_outline,
                              color: CouleursApp.texteSec, size: 20),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // ── Bouton principal ──────────────────────────
                EntreeAnimee(
                  delai: const Duration(milliseconds: 550),
                  enfant: AppBouton(
                    label: 'Se connecter',
                    onPressed: _connexionSimple,
                    estChargement: _chargement,
                    icone: Icons.login_rounded,
                  ),
                ),
                const SizedBox(height: 16),

                // ── Continuer sans compte ─────────────────────
                EntreeAnimee(
                  delai: const Duration(milliseconds: 700),
                  enfant: TextButton(
                    onPressed: () => context.go('/accueil'),
                    child: Text(
                      'Continuer en tant qu\'invité',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: CouleursApp.texteSec,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
