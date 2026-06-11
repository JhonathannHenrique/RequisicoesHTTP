class PokemonModel {
  final int id;
  final String name;
  final String imageUrl;
  final List<String> types;
  final double height;
  final double weight;
  final Map<String, int> stats;

  PokemonModel({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.types,
    required this.height,
    required this.weight,
    required this.stats,
  });

  factory PokemonModel.fromJson(Map<String, dynamic> json) {
    String imgUrl = '';
    final sprites = json['sprites'];
    if (sprites != null) {
      final other = sprites['other'];
      if (other != null) {
        final officialArtwork = other['official-artwork'];
        if (officialArtwork != null) {
          imgUrl = officialArtwork['front_default'] ?? '';
        }
      }
      if (imgUrl.isEmpty) {
        imgUrl = sprites['front_default'] ?? '';
      }
    }

    final List<String> extractedTypes = [];
    final typesList = json['types'] as List?;
    if (typesList != null) {
      for (var typeEntry in typesList) {
        final typeObj = typeEntry['type'];
        if (typeObj != null && typeObj['name'] != null) {
          extractedTypes.add(typeObj['name'] as String);
        }
      }
    }

    final Map<String, int> extractedStats = {};
    final statsList = json['stats'] as List?;
    if (statsList != null) {
      for (var statEntry in statsList) {
        final statObj = statEntry['stat'];
        final baseStat = statEntry['base_stat'];
        if (statObj != null && statObj['name'] != null && baseStat != null) {
          extractedStats[statObj['name'] as String] = baseStat as int;
        }
      }
    }

    final int rawHeight = json['height'] ?? 0;
    final int rawWeight = json['weight'] ?? 0;

    return PokemonModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      imageUrl: imgUrl,
      types: extractedTypes,
      height: rawHeight / 10.0,
      weight: rawWeight / 10.0,
      stats: extractedStats,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'image_url': imageUrl,
      'types': types,
      'height': height,
      'weight': weight,
      'stats': stats,
    };
  }
}
