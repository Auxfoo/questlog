/// Application-wide constants.
abstract class AppConstants {
  static const String appName = 'QuestLog';
  static const String appVersion = '1.0.0';

  // Storage keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
  static const String trendingGamesKey = 'trending_games';
  static const String libraryKey = 'user_library';
  static const String themeKey = 'theme_mode';
  static const String onboardingKey = 'onboarding_complete';

  // Pagination
  static const int pageSize = 20;

  // Debounce duration for search
  static const Duration searchDebounce = Duration(milliseconds: 500);

  // Animation durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 350);
  static const Duration longAnimation = Duration(milliseconds: 500);
}

/// Game status enum for library management.
enum GameStatus {
  playing('playing', 'Currently Playing'),
  completed('completed', 'Completed'),
  backlog('backlog', 'Backlog'),
  dropped('dropped', 'Dropped');

  const GameStatus(this.value, this.displayName);

  final String value;
  final String displayName;

  static GameStatus fromString(String value) {
    return GameStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => GameStatus.backlog,
    );
  }
}
