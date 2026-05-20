import 'package:flutter/material.dart';

/// Carte générique de l'application
///
/// Fond blanc, radius 16, ombre subtile, padding 16.
/// Supporte le tap via [onTap].
class AppCarte extends StatelessWidget {
  final Widget enfant;
  final EdgeInsets? rembourrage;
  final VoidCallback? onTap;

  const AppCarte({
    super.key,
    required this.enfant,
    this.rembourrage,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: rembourrage ?? const EdgeInsets.all(16),
            child: enfant,
          ),
        ),
      ),
    );
  }
}
