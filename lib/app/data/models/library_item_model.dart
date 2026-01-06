import '../../core/constants/app_constants.dart';

/// Represents a game in the user's library with progress tracking.
class LibraryItem {
  const LibraryItem({
    required this.id,
    required this.userId,
    required this.gameId,
    required this.gameName,
    this.gameImage,
    required this.status,
    this.progress = 0,
    this.addedAt,
    this.updatedAt,
  });

  final String id;
  final String userId;
  final int gameId;
  final String gameName;
  final String? gameImage;
  final GameStatus status;
  final int progress;
  final DateTime? addedAt;
  final DateTime? updatedAt;

  factory LibraryItem.fromJson(Map<String, dynamic> json) {
    return LibraryItem(
      id: json['id'] as String? ?? json['_id'] as String? ?? '',
      userId: json['user_id'] as String? ?? json['userId'] as String? ?? '',
      gameId: json['game_id'] as int? ?? json['gameId'] as int? ?? 0,
      gameName:
          json['game_name'] as String? ?? json['gameName'] as String? ?? '',
      gameImage: json['game_image'] as String? ?? json['gameImage'] as String?,
      status: GameStatus.fromString(json['status'] as String? ?? 'backlog'),
      progress: json['progress'] as int? ?? 0,
      addedAt: json['added_at'] != null
          ? DateTime.tryParse(json['added_at'] as String)
          : json['addedAt'] != null
              ? DateTime.tryParse(json['addedAt'] as String)
              : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : json['updatedAt'] != null
              ? DateTime.tryParse(json['updatedAt'] as String)
              : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'game_id': gameId,
      'game_name': gameName,
      'game_image': gameImage,
      'status': status.value,
      'progress': progress,
      'added_at': addedAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Create a copy with updated fields
  LibraryItem copyWith({
    String? id,
    String? userId,
    int? gameId,
    String? gameName,
    String? gameImage,
    GameStatus? status,
    int? progress,
    DateTime? addedAt,
    DateTime? updatedAt,
  }) {
    return LibraryItem(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      gameId: gameId ?? this.gameId,
      gameName: gameName ?? this.gameName,
      gameImage: gameImage ?? this.gameImage,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      addedAt: addedAt ?? this.addedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Check if game is completed
  bool get isCompleted => progress >= 100 || status == GameStatus.completed;

  /// Get progress color based on percentage
  String get progressLabel {
    if (progress == 0) return 'Not started';
    if (progress < 25) return 'Just started';
    if (progress < 50) return 'In progress';
    if (progress < 75) return 'Halfway there';
    if (progress < 100) return 'Almost done';
    return 'Completed!';
  }
}

/// Sort modes for library items
enum SortMode {
  dateAdded,
  nameAsc,
  nameDesc,
  progressAsc,
  progressDesc,
}
