class Review {
  final String id;
  final String userId;
  final String userName;
  final int gameId;
  final String gameName;
  final double rating;
  final String content;
  final DateTime createdAt;

  Review({
    required this.id,
    required this.userId,
    required this.userName,
    required this.gameId,
    required this.gameName,
    required this.rating,
    required this.content,
    required this.createdAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] as String? ?? json['_id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      userName: json['user_name'] as String? ?? 'Anonymous',
      gameId: json['game_id'] as int? ?? 0,
      gameName: json['game_name'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      content: json['content'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'user_name': userName,
      'game_id': gameId,
      'game_name': gameName,
      'rating': rating,
      'content': content,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
