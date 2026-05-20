import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../composants/communs/bouton.dart';
import '../../fournisseurs/fournisseur_utilisateur.dart';
import '../../noyau/theme.dart';

/// Écran de choix du pseudo (après la première connexion)
class EcranPseudo extends ConsumerStatefulWidget {
  const EcranPseudo({super.key});

  @override
  ConsumerState<EcranPseudo> createState() => _EcranPseudoState();
}

class _EcranPseudoState extends ConsumerState<EcranPseudo> {
  final _champPseudo = TextEditingController();
  bool _chargement = false;
  bool _verification = false;
  bool? _disponible;
  String? _erreur;

  @override
  void initState() {
    super.initState();
    _champPseudo.addListener(_surChangementPseudo);
  }

  @override
  void dispose() {
    _champPseudo.removeListener(_surChangementPseudo);
    _champPseudo.dispose();
    super.dispose();
  }

  // Délai avant vérification (debounce)
  Future<void> _surChangementPseudo() async {
    final texte = _champPseudo.text.trim();

    if (texte.length < 3) {
      setState(() {
        _disponible = null;
        _erreur = texte.isEmpty
            ? null
            : 'Le pseudo doit contenir au moins 3 caractères.';
      });
      return;
    }

    if (texte.length > 20) {
      setState(() {
        _disponible = null;
        _erreur = 'Le pseudo ne peut pas dépasser 20 caractères.';
      });
      return;
    }

    // Validation format (lettres, chiffres, underscore)
    if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(texte)) {
      setState(() {
        _disponible = null;
        _erreur = 'Uniquement lettres, chiffres et _ autorisés.';
      });
      return;
    }

    setState(() {
      _verification = true;
      _erreur = null;
    });

    // Debounce 500ms
    await Future.delayed(const Duration(milliseconds: 500));
    if (_champPseudo.text.trim() != texte) return;

    try {
      final dispo = await verifierPseudo(ref, texte);
      if (mounted && _champPseudo.text.trim() == texte) {
        setState(() {
          _disponible = dispo;
          _verification = false;
          _erreur = dispo ? null : 'Ce pseudo est déjà pris.';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _verification = false;
          _disponible = null;
        });
      }
    }
  }

  Future<void> _creerProfil() async {
    final pseudo = _champPseudo.text.trim();
    if (pseudo.isEmpty || _disponible != true) return;

    setState(() => _chargement = true);

    try {
      await creerProfilUtilisateur(ref, pseudo);
      if (mounted) context.go('/accueil');
    } catch (e) {
      if (mounted) {
        setState(() => _chargement = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur : $e'),
            backgroundColor: CouleursApp.erreur,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pseudoValide = _disponible == true &&
        _champPseudo.text.trim().length >= 3 &&
        !_verification;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── En-tête ───────────────────────────────────
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: CouleursApp.primaireClair,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.person_outline_rounded,
                      color: CouleursApp.primaire, size: 28),
                ),
                const SizedBox(height: 20),

                Text(
                  'Choisissez votre pseudo',
                  style: GoogleFonts.sora(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: CouleursApp.texte,
                  ),
                ),
                const SizedBox(height: 8),

                Text(
                  'Ce nom sera affiché sur votre profil.',
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    color: CouleursApp.texteSec,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 32),

                // ── Champ pseudo ──────────────────────────────
                Text(
                  'Pseudo',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: CouleursApp.texte,
                  ),
                ),
                const SizedBox(height: 6),

                TextField(
                  controller: _champPseudo,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _creerProfil(),
                  maxLength: 20,
                  style: GoogleFonts.inter(
                      fontSize: 15, color: CouleursApp.texte),
                  decoration: InputDecoration(
                    hintText: 'ex: devmaster42',
                    hintStyle: GoogleFonts.inter(
                        fontSize: 15, color: CouleursApp.texteSec),
                    filled: true,
                    fillColor: CouleursApp.fond,
                    counterText: '',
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
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          const BorderSide(color: CouleursApp.erreur),
                    ),
                    // Indicateur de disponibilité
                    suffixIcon: _buildSuffixIcon(),
                  ),
                ),

                // ── Message d'état ────────────────────────────
                const SizedBox(height: 8),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: _buildMessageEtat(),
                ),

                const SizedBox(height: 32),

                // ── Bouton créer profil ───────────────────────
                AppBouton(
                  label: 'Créer mon profil',
                  onPressed: pseudoValide ? _creerProfil : null,
                  estChargement: _chargement,
                  icone: Icons.rocket_launch_rounded,
                ),

                const SizedBox(height: 24),

                // ── Règles du pseudo ──────────────────────────
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: CouleursApp.fond,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: CouleursApp.bordure),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Règles du pseudo :',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: CouleursApp.texte,
                          )),
                      const SizedBox(height: 6),
                      _regle('Entre 3 et 20 caractères'),
                      _regle('Lettres, chiffres et _ uniquement'),
                      _regle('Unique sur la plateforme'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget? _buildSuffixIcon() {
    if (_champPseudo.text.trim().isEmpty) return null;
    if (_verification) {
      return const SizedBox(
        width: 20,
        height: 20,
        child: Padding(
          padding: EdgeInsets.all(12),
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    if (_disponible == true) {
      return const Icon(Icons.check_circle_rounded,
          color: CouleursApp.succes, size: 22);
    }
    if (_disponible == false) {
      return const Icon(Icons.cancel_rounded,
          color: CouleursApp.erreur, size: 22);
    }
    return null;
  }

  Widget _buildMessageEtat() {
    if (_erreur != null) {
      return Row(
        key: const ValueKey('erreur'),
        children: [
          const Icon(Icons.info_outline_rounded,
              color: CouleursApp.erreur, size: 14),
          const SizedBox(width: 6),
          Text(_erreur!,
              style: GoogleFonts.inter(
                  fontSize: 12, color: CouleursApp.erreur)),
        ],
      );
    }
    if (_disponible == true) {
      return Row(
        key: const ValueKey('dispo'),
        children: [
          const Icon(Icons.check_circle_outline_rounded,
              color: CouleursApp.succes, size: 14),
          const SizedBox(width: 6),
          Text('Pseudo disponible !',
              style: GoogleFonts.inter(
                  fontSize: 12,
                  color: CouleursApp.succes,
                  fontWeight: FontWeight.w500)),
        ],
      );
    }
    return const SizedBox.shrink(key: ValueKey('vide'));
  }

  Widget _regle(String texte) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          const Icon(Icons.circle, size: 4, color: CouleursApp.texteSec),
          const SizedBox(width: 8),
          Text(texte,
              style: GoogleFonts.inter(
                  fontSize: 12, color: CouleursApp.texteSec)),
        ],
      ),
    );
  }
}
