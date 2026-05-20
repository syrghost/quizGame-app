import 'package:flutter/material.dart';

/// Un composant réutilisable pour ajouter des animations d'entrée fluides (fade-in + slide-up)
/// à n'importe quel widget avec possibilité d'ajouter un délai pour des effets de cascade.
class EntreeAnimee extends StatefulWidget {
  final Widget enfant;
  final Duration duree;
  final Duration delai;
  final double deplacementY;

  const EntreeAnimee({
    super.key,
    required this.enfant,
    this.duree = const Duration(milliseconds: 600),
    this.delai = Duration.zero,
    this.deplacementY = 24.0,
  });

  @override
  State<EntreeAnimee> createState() => _EntreeAnimeeState();
}

class _EntreeAnimeeState extends State<EntreeAnimee> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animationOpacity;
  late Animation<double> _animationTranslation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duree);
    _animationOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _animationTranslation = Tween<double>(begin: widget.deplacementY, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    if (widget.delai == Duration.zero) {
      _controller.forward();
    } else {
      Future.delayed(widget.delai, () {
        if (mounted) {
          _controller.forward();
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _animationOpacity.value,
          child: Transform.translate(
            offset: Offset(0.0, _animationTranslation.value),
            child: child,
          ),
        );
      },
      child: widget.enfant,
    );
  }
}
