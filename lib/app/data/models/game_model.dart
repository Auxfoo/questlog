/// Represents a game from the RAWG.io API.
///
/// Uses factory constructors for JSON parsing to maintain
/// immutability and type safety.
class Game {
  const Game({
    required this.id,
    required this.slug,
    required this.name,
    this.backgroundImage,
    required this.rating,
    this.metacritic,
    this.released,
    required this.genres,
    required this.platforms,
    this.playtime = 0,
    this.ratingsCount = 0,
    this.description,
    this.screenshots = const [],
  });

  final int id;
  final String slug;
  final String name;
  final String? backgroundImage;
  final double rating;
  final int? metacritic;
  final String? released;
  final List<Genre> genres;
  final List<Platform> platforms;
  final int playtime;
  final int ratingsCount;
  final String? description;
  final List<Screenshot> screenshots;

  Game copyWith({
    int? id,
    String? slug,
    String? name,
    String? backgroundImage,
    double? rating,
    int? metacritic,
    String? released,
    List<Genre>? genres,
    List<Platform>? platforms,
    int? playtime,
    int? ratingsCount,
    String? description,
    List<Screenshot>? screenshots,
  }) {
    return Game(
      id: id ?? this.id,
      slug: slug ?? this.slug,
      name: name ?? this.name,
      backgroundImage: backgroundImage ?? this.backgroundImage,
      rating: rating ?? this.rating,
      metacritic: metacritic ?? this.metacritic,
      released: released ?? this.released,
      genres: genres ?? this.genres,
      platforms: platforms ?? this.platforms,
      playtime: playtime ?? this.playtime,
      ratingsCount: ratingsCount ?? this.ratingsCount,
      description: description ?? this.description,
      screenshots: screenshots ?? this.screenshots,
    );
  }

  /// Creates a Game from RAWG.io JSON response
  factory Game.fromJson(Map<String, dynamic> json) {
    return Game(
      id: json['id'] as int,
      slug: json['slug'] as String? ?? '',
      name: json['name'] as String? ?? 'Unknown Game',
      backgroundImage: json['background_image'] as String?,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      metacritic: json['metacritic'] as int?,
      released: json['released'] as String?,
      playtime: json['playtime'] as int? ?? 0,
      ratingsCount: json['ratings_count'] as int? ?? 0,
      description:
          json['description_raw'] as String? ?? json['description'] as String?,
      genres: (json['genres'] as List<dynamic>?)
              ?.map((g) => Genre.fromJson(g as Map<String, dynamic>))
              .toList() ??
          [],
      platforms: (json['platforms'] as List<dynamic>?)
              ?.map((p) => Platform.fromJson(p as Map<String, dynamic>))
              .toList() ??
          [],
      screenshots: (json['short_screenshots'] as List<dynamic>?)
              ?.map((s) => Screenshot.fromJson(s as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  /// Converts to JSON for local storage caching
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'slug': slug,
      'name': name,
      'background_image': backgroundImage,
      'rating': rating,
      'metacritic': metacritic,
      'released': released,
      'playtime': playtime,
      'ratings_count': ratingsCount,
      'description_raw': description,
      'genres': genres.map((g) => g.toJson()).toList(),
      'platforms': platforms.map((p) => p.toJson()).toList(),
      'short_screenshots': screenshots.map((s) => s.toJson()).toList(),
    };
  }

  /// Get formatted release year
  String get releaseYear {
    if (released == null || released!.isEmpty) return 'TBA';
    try {
      return released!.split('-').first;
    } catch (_) {
      return 'TBA';
    }
  }

  /// Get comma-separated genre names
  String get genreNames {
    if (genres.isEmpty) return 'Unknown';
    return genres.take(3).map((g) => g.name).join(', ');
  }

  /// Get primary platform names
  String get platformNames {
    if (platforms.isEmpty) return 'Unknown';
    return platforms.take(3).map((p) => p.name).join(', ');
  }
}

/// Genre model
class Genre {
  const Genre({required this.id, required this.name});

  final int id;
  final String name;

  factory Genre.fromJson(Map<String, dynamic> json) {
    return Genre(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'name': name};
}

/// Platform model
class Platform {
  const Platform({required this.id, required this.name});

  final int id;
  final String name;

  factory Platform.fromJson(Map<String, dynamic> json) {
    final platform = json['platform'] as Map<String, dynamic>?;
    return Platform(
      id: platform?['id'] as int? ?? 0,
      name: platform?['name'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'platform': {'id': id, 'name': name}
      };
}

/// Screenshot model
class Screenshot {
  const Screenshot({required this.id, required this.image});

  final int id;
  final String image;

  factory Screenshot.fromJson(Map<String, dynamic> json) {
    return Screenshot(
      id: json['id'] as int? ?? -1,
      image: json['image'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'image': image};
}
