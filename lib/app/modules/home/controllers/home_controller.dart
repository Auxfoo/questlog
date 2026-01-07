import 'package:get/get.dart';

import '../../../core/utils/network_service.dart';
import '../../../core/utils/storage_service.dart';
import '../../../data/models/game_model.dart';
import '../../../data/repositories/game_repository.dart';
import '../../../routes/app_routes.dart';

/// Controller for the Home screen.
class HomeController extends GetxController {
  HomeController({required this.repository});

  final GameRepository repository;

  // ═══════════════════════════════════════════════════════════════
  // OBSERVABLE STATE
  // ═══════════════════════════════════════════════════════════════

  final RxList<Game> trendingGames = <Game>[].obs;
  final RxList<Game> newReleases = <Game>[].obs;
  final RxList<Game> upcomingGames = <Game>[].obs;

  // New Categories
  final RxList<Game> topRatedGames = <Game>[].obs;
  final RxList<Game> indieGames = <Game>[].obs;
  final RxList<Game> rpgGames = <Game>[].obs;
  final RxList<Game> actionGames = <Game>[].obs;
  final RxList<Game> puzzleGames = <Game>[].obs;
  final RxList<Game> shooterGames = <Game>[].obs;
  final RxList<Game> racingGames = <Game>[].obs;
  final RxList<Game> platformerGames = <Game>[].obs;

  final RxBool isLoading = true.obs;
  final RxBool isLoadingNewReleases = true.obs;
  final RxBool isLoadingUpcoming = true.obs;

  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isOfflineMode = false.obs;

  final RxInt currentNavIndex = 0.obs;

  // ═══════════════════════════════════════════════════════════════
  // LIFECYCLE
  // ═══════════════════════════════════════════════════════════════

  @override
  void onInit() {
    super.onInit();
    _loadAllData();
  }

  // ═══════════════════════════════════════════════════════════════
  // PUBLIC METHODS
  // ═══════════════════════════════════════════════════════════════

  /// Refresh all data
  Future<void> onRefresh() async {
    await _loadAllData();
  }

  /// Navigate to game detail
  void openGameDetail(Game game) {
    Get.toNamed(
      AppRoutes.gameDetail,
      arguments: {'gameId': game.id, 'game': game},
    );
  }

  /// Navigate to search
  void openSearch() {
    Get.toNamed(AppRoutes.search);
  }

  /// Navigate to library
  void openLibrary() {
    Get.toNamed(AppRoutes.library);
  }

  /// Navigate to profile
  void openProfile() {
    Get.toNamed(AppRoutes.profile);
  }

  /// Handle bottom navigation
  void onNavTap(int index) {
    currentNavIndex.value = index;
    // No need to push routes, IndexedStack handles it
  }

  /// Logout user
  Future<void> logout() async {
    final storage = Get.find<StorageService>();
    await storage.clearAll();
    Get.offAllNamed(AppRoutes.login);
  }

  /// Navigate to category games screen
  void navigateToCategory(String sectionTitle, String? category) {
    // Map section titles to category types and genre IDs
    final Map<String, Map<String, dynamic>> categoryConfig = {
      'Trending': {'type': 'trending', 'genreId': 0},
      'New Releases': {'type': 'new', 'genreId': 0},
      'Coming Soon': {'type': 'upcoming', 'genreId': 0},
      'All-Time Top Rated': {'type': 'top_rated', 'genreId': 0},
      'Indie Darlings': {'type': 'genre', 'genreId': 51},
      'Epic RPGs': {'type': 'genre', 'genreId': 5},
      'High-Octane Action': {'type': 'genre', 'genreId': 4},
      'Brain Teasers': {'type': 'genre', 'genreId': 7},
      'Trigger Happy': {'type': 'genre', 'genreId': 2},
      'Need for Speed': {'type': 'genre', 'genreId': 1},
      'Platformer Classics': {'type': 'genre', 'genreId': 83},
    };

    final config =
        categoryConfig[sectionTitle] ?? {'type': 'trending', 'genreId': 0};

    // Navigate to category games screen
    Get.toNamed(
      AppRoutes.categoryGames,
      arguments: {
        'title': sectionTitle,
        'type': config['type'],
        'genreId': config['genreId'],
      },
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // PRIVATE METHODS
  // ═══════════════════════════════════════════════════════════════

  Future<void> _loadAllData() async {
    isOfflineMode.value = !Get.find<NetworkService>().isConnected.value;

    await Future.wait([
      _fetchTrendingGames(),
      _fetchNewReleases(),
      _fetchUpcomingGames(),

      // Fetch new categories
      _fetchTopRatedGames(),
      _fetchGenreGames(51, indieGames), // Indie
      _fetchGenreGames(5, rpgGames), // RPG
      _fetchGenreGames(4, actionGames), // Action
      _fetchGenreGames(7, puzzleGames), // Puzzle
      _fetchGenreGames(2, shooterGames), // Shooter
      _fetchGenreGames(1, racingGames), // Racing
      _fetchGenreGames(83, platformerGames), // Platformer
    ]);
  }

  Future<void> _fetchTrendingGames() async {
    isLoading.value = true;
    hasError.value = false;

    try {
      final games = await repository.getTrendingGames();
      trendingGames.assignAll(games);
    } on NetworkException catch (e) {
      _handleOfflineMode(e.message);
    } catch (e) {
      hasError.value = true;
      errorMessage.value = 'Failed to load trending games';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _fetchNewReleases() async {
    isLoadingNewReleases.value = true;

    try {
      final games = await repository.getNewReleases();
      newReleases.assignAll(games);
    } catch (e) {
      // Silently fail for secondary sections
    } finally {
      isLoadingNewReleases.value = false;
    }
  }

  Future<void> _fetchUpcomingGames() async {
    isLoadingUpcoming.value = true;

    try {
      final games = await repository.getUpcomingGames();
      upcomingGames.assignAll(games);
    } catch (e) {
      // Silently fail for secondary sections
    } finally {
      isLoadingUpcoming.value = false;
    }
  }

  Future<void> _fetchTopRatedGames() async {
    try {
      final games = await repository.getTopRatedGames();
      topRatedGames.assignAll(games);
    } catch (e) {
      // Silently fail
    }
  }

  Future<void> _fetchGenreGames(int genreId, RxList<Game> targetList) async {
    try {
      final games = await repository.getGamesByGenre(genreId);
      targetList.assignAll(games);
    } catch (e) {
      // Silently fail
    }
  }

  void _handleOfflineMode(String message) {
    isOfflineMode.value = true;

    // Load cached data
    final storage = Get.find<StorageService>();
    final cachedGames = storage.getTrendingGames();

    if (cachedGames.isNotEmpty) {
      trendingGames.assignAll(cachedGames);
      Get.snackbar(
        'Offline Mode',
        'Showing cached data. Pull to refresh when online.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } else {
      hasError.value = true;
      errorMessage.value = message;
    }
  }
}
