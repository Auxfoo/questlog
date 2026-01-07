import 'package:get/get.dart';

import '../../../data/models/game_model.dart';
import '../../../data/repositories/game_repository.dart';
import '../../../routes/app_routes.dart';

/// Controller for the Category Games screen.
/// Displays a full list of games for a specific category/genre.
class CategoryGamesController extends GetxController {
  CategoryGamesController({required this.repository});

  final GameRepository repository;

  // Category info
  final RxString categoryTitle = ''.obs;
  final RxString categoryType = ''.obs;
  final RxInt genreId = 0.obs;

  // Games list
  final RxList<Game> games = <Game>[].obs;
  final RxBool isLoading = true.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;

  // Pagination
  final RxInt currentPage = 1.obs;
  final RxBool hasMorePages = true.obs;
  final RxBool isLoadingMore = false.obs;

  @override
  void onInit() {
    super.onInit();

    // Get arguments
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null) {
      categoryTitle.value = args['title'] ?? 'Games';
      categoryType.value = args['type'] ?? 'trending';
      genreId.value = args['genreId'] ?? 0;
    }

    _loadGames();
  }

  /// Load games based on category type
  Future<void> _loadGames() async {
    isLoading.value = true;
    hasError.value = false;
    currentPage.value = 1;

    try {
      List<Game> loadedGames;

      switch (categoryType.value) {
        case 'trending':
          loadedGames = await repository.getTrendingGames(page: 1);
          break;
        case 'new':
          loadedGames = await repository.getNewReleases(page: 1);
          break;
        case 'upcoming':
          loadedGames = await repository.getUpcomingGames(page: 1);
          break;
        case 'top_rated':
          loadedGames = await repository.getTopRatedGames(page: 1);
          break;
        case 'genre':
          loadedGames =
              await repository.getGamesByGenre(genreId.value, page: 1);
          break;
        default:
          loadedGames = await repository.getTrendingGames(page: 1);
      }

      games.assignAll(loadedGames);
      hasMorePages.value = loadedGames.length >= 20;
    } catch (e) {
      hasError.value = true;
      errorMessage.value = 'Failed to load games';
    } finally {
      isLoading.value = false;
    }
  }

  /// Load more games for pagination
  Future<void> loadMore() async {
    if (isLoadingMore.value || !hasMorePages.value) return;

    isLoadingMore.value = true;
    currentPage.value++;

    try {
      List<Game> moreGames;

      switch (categoryType.value) {
        case 'trending':
          moreGames =
              await repository.getTrendingGames(page: currentPage.value);
          break;
        case 'new':
          moreGames = await repository.getNewReleases(page: currentPage.value);
          break;
        case 'upcoming':
          moreGames =
              await repository.getUpcomingGames(page: currentPage.value);
          break;
        case 'top_rated':
          moreGames =
              await repository.getTopRatedGames(page: currentPage.value);
          break;
        case 'genre':
          moreGames = await repository.getGamesByGenre(genreId.value,
              page: currentPage.value);
          break;
        default:
          moreGames = [];
      }

      games.addAll(moreGames);
      hasMorePages.value = moreGames.length >= 20;
    } catch (e) {
      currentPage.value--;
    } finally {
      isLoadingMore.value = false;
    }
  }

  /// Refresh games
  Future<void> onRefresh() async {
    await _loadGames();
  }

  /// Navigate to game detail
  void openGameDetail(Game game) {
    Get.toNamed(
      AppRoutes.gameDetail,
      arguments: {'gameId': game.id, 'game': game},
    );
  }
}
