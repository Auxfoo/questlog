import 'package:get/get.dart';

import '../../core/utils/network_service.dart';
import '../../core/utils/storage_service.dart';
import '../models/game_model.dart';
import '../models/trailer_model.dart';
import '../models/review_model.dart';
import '../providers/game_provider.dart';

/// Repository for game data.
/// Implements the "cache-first" pattern for offline support.
class GameRepository {
  GameRepository({required this.provider});

  final GameProvider provider;

  StorageService get _storage => Get.find<StorageService>();
  NetworkService get _network => Get.find<NetworkService>();

  /// Get trending games with offline fallback.
  /// Strategy: Try API first, cache on success, fallback to cache on failure.
  Future<List<Game>> getTrendingGames({int page = 1}) async {
    try {
      // Check network
      if (!_network.isConnected.value) {
        return _storage.getTrendingGames();
      }

      // Fetch from API
      final games = await provider.getTrendingGames(page: page);

      // Cache for offline use (only first page)
      if (page == 1) {
        await _storage.saveTrendingGames(games);
      }

      return games;
    } on NetworkException {
      // Network error - return cached data
      return _storage.getTrendingGames();
    } catch (e) {
      // Other error - try cache, rethrow if empty
      final cached = _storage.getTrendingGames();
      if (cached.isNotEmpty) return cached;
      rethrow;
    }
  }

  /// Get top rated games
  Future<List<Game>> getTopRatedGames({int page = 1}) async {
    return provider.getTopRatedGames(page: page);
  }

  Future<List<Game>> searchGames(String query, {int page = 1}) async {
    return provider.searchGames(query, page: page);
  }

  /// Get game details
  Future<Game> getGameDetails(int gameId) async {
    return provider.getGameDetails(gameId);
  }

  /// Get games by genre
  Future<List<Game>> getGamesByGenre(int genreId, {int page = 1}) async {
    return provider.getGamesByGenre(genreId, page: page);
  }

  /// Get new releases
  Future<List<Game>> getNewReleases({int page = 1}) async {
    return provider.getNewReleases(page: page);
  }

  /// Get upcoming games
  Future<List<Game>> getUpcomingGames({int page = 1}) async {
    return provider.getUpcomingGames(page: page);
  }

  /// Get game trailers
  Future<List<Trailer>> getGameTrailers(int gameId) async {
    return provider.getGameTrailers(gameId);
  }

  /// Get game screenshots
  Future<List<Screenshot>> getGameScreenshots(int gameId) async {
    return provider.getGameScreenshots(gameId);
  }

  /// Get similar games
  Future<List<Game>> getSimilarGames(int gameId) async {
    return provider.getSimilarGames(gameId);
  }

  /// Get game reviews
  Future<List<Review>> getGameReviews(int gameId) async {
    return provider.getGameReviews(gameId);
  }

  /// Submit review
  Future<Review> submitReview(
      int gameId, String gameName, double rating, String content) async {
    return provider.submitReview(gameId, gameName, rating, content);
  }
}
