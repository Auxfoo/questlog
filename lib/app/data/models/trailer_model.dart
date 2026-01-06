/// Model for a game trailer/movie from RAWG.io
class Trailer {
  const Trailer({
    required this.id,
    required this.name,
    required this.preview,
    required this.data,
  });

  final int id;
  final String name;
  final String preview;
  final Map<String, String> data;

  factory Trailer.fromJson(Map<String, dynamic> json) {
    return Trailer(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? 'Trailer',
      preview: json['preview'] as String? ?? '',
      data: (json['data'] as Map<String, dynamic>?)?.map(
            (key, value) => MapEntry(key, value.toString()),
          ) ??
          {},
    );
  }

  /// Get the best quality video URL (max or 480)
  String get videoUrl {
    return data['max'] ?? data['480'] ?? '';
  }
}
