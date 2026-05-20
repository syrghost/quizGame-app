import 'package:flutter/material.dart';

/// Widget d'affichage de code avec coloration syntaxique basique
///
/// [code] : le code source à afficher
/// [langage] : langage optionnel affiché en en-tête
class BlocCode extends StatelessWidget {
  final String code;
  final String? langage;
  final bool estSombre;

  const BlocCode({
    super.key,
    required this.code,
    this.langage,
    this.estSombre = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: estSombre ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: estSombre ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête avec le nom du langage
          if (langage != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: estSombre ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Text(
                langage!.toLowerCase(),
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11,
                  color: estSombre ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

          // Corps du code
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(16),
            child: _CodeColore(code: code, estSombre: estSombre),
          ),
        ],
      ),
    );
  }
}

/// Widget interne qui colore le code ligne par ligne
class _CodeColore extends StatelessWidget {
  final String code;
  final bool estSombre;

  const _CodeColore({required this.code, required this.estSombre});

  @override
  Widget build(BuildContext context) {
    final lignes = code.split('\n');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: lignes.map((ligne) => _LigneCode(ligne: ligne, estSombre: estSombre)).toList(),
    );
  }
}

/// Coloration d'une ligne de code
class _LigneCode extends StatelessWidget {
  final String ligne;
  final bool estSombre;

  const _LigneCode({required this.ligne, required this.estSombre});

  // Regex statique construite une seule fois
  static final RegExp _regex = RegExp(
    // strings double quotes
    r'("(?:[^"\\]|\\.)*")'
    // strings single quotes
    r"|('(?:[^'\\]|\\.)*')"
    // nombres
    r'|(\b\d+\.?\d*\b)'
    // mots-clés
    r'|(\b(?:def|return|const|let|var|function|class|if|else|for|while|import|from|export|async|await|new|null|true|false|void|final|static|extends|implements|try|catch|throw|in|of|type|interface|enum)\b)',
  );

  List<TextSpan> _colorerLigne(String ligne) {
    final indexCommentaire = _trouverCommentaire(ligne);
    final partieCode = indexCommentaire >= 0
        ? ligne.substring(0, indexCommentaire)
        : ligne;
    final partieCommentaire =
        indexCommentaire >= 0 ? ligne.substring(indexCommentaire) : null;

    final spans = <TextSpan>[];
    spans.addAll(_colorerCode(partieCode));

    if (partieCommentaire != null) {
      spans.add(TextSpan(
        text: partieCommentaire,
        style: TextStyle(color: estSombre ? const Color(0xFF64748B) : const Color(0xFF94A3B8)),
      ));
    }

    return spans;
  }

  /// Trouve l'index du début d'un commentaire (# ou //) hors string
  int _trouverCommentaire(String ligne) {
    bool dansString = false;
    String debutString = '';

    for (int i = 0; i < ligne.length; i++) {
      final c = ligne[i];
      if (!dansString && (c == '"' || c == "'")) {
        dansString = true;
        debutString = c;
        continue;
      }
      if (dansString && c == debutString) {
        dansString = false;
        continue;
      }
      if (!dansString) {
        if (c == '#') return i;
        if (i < ligne.length - 1 && c == '/' && ligne[i + 1] == '/') {
          return i;
        }
      }
    }
    return -1;
  }

  List<TextSpan> _colorerCode(String texte) {
    if (texte.isEmpty) return [const TextSpan(text: '')];

    final spans = <TextSpan>[];
    int dernierePosition = 0;

    final couleurTexte = estSombre ? const Color(0xFFF8FAFC) : const Color(0xFF0F172A);
    final couleurString = estSombre ? const Color(0xFF34D399) : const Color(0xFF059669);
    final couleurNombre = estSombre ? const Color(0xFFFBBF24) : const Color(0xFFEA580C);
    final couleurKeyword = estSombre ? const Color(0xFF60A5FA) : const Color(0xFF1D4ED8);

    for (final match in _regex.allMatches(texte)) {
      // Texte avant le match → couleur normale
      if (match.start > dernierePosition) {
        spans.add(TextSpan(
          text: texte.substring(dernierePosition, match.start),
          style: TextStyle(color: couleurTexte),
        ));
      }

      final matched = match.group(0)!;

      if (match.group(1) != null || match.group(2) != null) {
        // String → vert
        spans.add(TextSpan(
          text: matched,
          style: TextStyle(color: couleurString),
        ));
      } else if (match.group(3) != null) {
        // Nombre → orange
        spans.add(TextSpan(
          text: matched,
          style: TextStyle(color: couleurNombre),
        ));
      } else if (match.group(4) != null) {
        // Mot-clé → bleu
        spans.add(TextSpan(
          text: matched,
          style: TextStyle(
            color: couleurKeyword,
            fontWeight: FontWeight.w600,
          ),
        ));
      }

      dernierePosition = match.end;
    }

    // Texte restant
    if (dernierePosition < texte.length) {
      spans.add(TextSpan(
        text: texte.substring(dernierePosition),
        style: TextStyle(color: couleurTexte),
      ));
    }

    return spans;
  }

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(
          fontFamily: 'monospace',
          fontSize: 13,
          height: 1.6,
        ),
        children: _colorerLigne(ligne),
      ),
    );
  }
}
