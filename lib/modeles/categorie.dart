/// Modèle représentant une catégorie de quiz
class Categorie {
  final String id;
  final String slug;
  final String nom;
  final String icone;
  final String couleur;
  final String couleurFond;
  final int totalQuestions;

  const Categorie({
    required this.id,
    required this.slug,
    required this.nom,
    required this.icone,
    required this.couleur,
    required this.couleurFond,
    required this.totalQuestions,
  });

  /// Retourne l'URL de l'icône officielle via le CDN Devicon si disponible
  String? get officialIconUrl {
    switch (slug.toLowerCase()) {
      case 'python':
        return 'https://cdn.jsdelivr.net/gh/devicons/devicon/icons/python/python-original.svg';
      case 'javascript':
        return 'https://cdn.jsdelivr.net/gh/devicons/devicon/icons/javascript/javascript-original.svg';
      case 'typescript':
        return 'https://cdn.jsdelivr.net/gh/devicons/devicon/icons/typescript/typescript-original.svg';
      case 'react':
        return 'https://cdn.jsdelivr.net/gh/devicons/devicon/icons/react/react-original.svg';
      case 'docker':
        return 'https://cdn.jsdelivr.net/gh/devicons/devicon/icons/docker/docker-original.svg';
      case 'git':
        return 'https://cdn.jsdelivr.net/gh/devicons/devicon/icons/git/git-original.svg';
      case 'sql':
        return 'https://cdn.jsdelivr.net/gh/devicons/devicon/icons/mysql/mysql-original.svg';
      case 'css':
        return 'https://cdn.jsdelivr.net/gh/devicons/devicon/icons/css3/css3-original.svg';
      case 'rust':
        return 'https://cdn.jsdelivr.net/gh/devicons/devicon/icons/rust/rust-original.svg';
      case 'go':
        return 'https://cdn.jsdelivr.net/gh/devicons/devicon/icons/go/go-original.svg';
      default:
        return null;
    }
  }

  /// Crée une Categorie à partir d'un JSON Supabase
  factory Categorie.fromJson(Map<String, dynamic> json) {
    final slug = json['slug'] as String? ?? '';
    
    // Mappage des icônes texte de la BDD vers des Emojis pour le fallback
    String iconeBase = json['icon'] as String? ?? '📁';
    String iconeEmoji = iconeBase;
    switch (iconeBase) {
      case 'logo-react': iconeEmoji = '⚛️'; break;
      case 'code-slash': iconeEmoji = '⌨️'; break;
      case 'cog': iconeEmoji = '⚙️'; break;
      case 'git-network': iconeEmoji = '🔀'; break;
      case 'git-branch': iconeEmoji = '🌿'; break;
      case 'cube': iconeEmoji = '🐳'; break; // Docker
      case 'server': iconeEmoji = '🗄️'; break; // SQL
      case 'logo-javascript': iconeEmoji = '🟨'; break;
      case 'globe': iconeEmoji = '🌐'; break;
      case 'logo-python': iconeEmoji = '🐍'; break;
      case 'color-palette': iconeEmoji = '🎨'; break; // CSS
    }

    // Couleurs par défaut selon le slug si absentes de la BDD
    String defaultColor = '#1D4ED8';
    String defaultBg = '#EFF6FF';
    
    if (slug == 'python') { defaultColor = '#F59E0B'; defaultBg = '#FEF3C7'; }
    else if (slug == 'javascript') { defaultColor = '#EAB308'; defaultBg = '#FEF08A'; }
    else if (slug == 'react') { defaultColor = '#0EA5E9'; defaultBg = '#E0F2FE'; }
    else if (slug == 'docker') { defaultColor = '#3B82F6'; defaultBg = '#DBEAFE'; }
    else if (slug == 'css') { defaultColor = '#8B5CF6'; defaultBg = '#EDE9FE'; }
    else if (slug == 'sql') { defaultColor = '#10B981'; defaultBg = '#D1FAE5'; }

    return Categorie(
      id: json['id'] as String,
      slug: slug,
      nom: json['name'] as String? ?? 'Inconnu',
      icone: iconeEmoji,
      couleur: json['color'] as String? ?? defaultColor,
      couleurFond: json['bg_color'] as String? ?? defaultBg,
      totalQuestions: json['total_questions'] as int? ?? 10,
    );
  }

  /// Convertit la catégorie en JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'slug': slug,
      'name': nom,
      'icon': icone,
      'color': couleur,
      'bg_color': couleurFond,
      'total_questions': totalQuestions,
    };
  }
}
