import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart' hide Response, MultipartFile, FormData;

import '../../core/utils/storage_service.dart';

import '../../core/constants/api_constants.dart';
import '../../core/utils/network_service.dart';
import '../models/game_model.dart';
import '../models/review_model.dart';
import '../models/trailer_model.dart';

/// Provider for RAWG.io API calls.
/// Handles fetching game data from the external API.
class GameProvider {
  GameProvider() {
    _dio = Dio(BaseOptions(
      baseUrl: ApiConstants.rawgBaseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      queryParameters: {
        'key': ApiConstants.rawgApiKey,
      },
    ));

    // Custom Backend Client
    _backendDio = Dio(BaseOptions(
      baseUrl: ApiConstants.backendBaseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
    ));

    // Add logging interceptor for debugging
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      logPrint: (obj) => debugPrint('🎮 RAWG API: $obj'),
    ));

    _backendDio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      logPrint: (obj) => debugPrint('🔙 BACKEND API: $obj'),
    ));
  }

  late final Dio _dio;
  late final Dio _backendDio;

  /// Fetch trending/popular games
  Future<List<Game>> getTrendingGames({int page = 1, int pageSize = 20}) async {
    try {
      final Response<Map<String, dynamic>> response = await _dio.get(
        '/games',
        queryParameters: {
          'ordering': '-rating',
          'page': page,
          'page_size': pageSize,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> results =
            response.data!['results'] as List<dynamic>;
        return results
            .map((json) => Game.fromJson(json as Map<String, dynamic>))
            .toList();
      }

      throw const ApiException(message: 'Failed to fetch trending games');
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Fetch top rated games (Metacritic)
  Future<List<Game>> getTopRatedGames({int page = 1, int pageSize = 20}) async {
    try {
      final Response<Map<String, dynamic>> response = await _dio.get(
        '/games',
        queryParameters: {
          'ordering': '-metacritic',
          'page': page,
          'page_size': pageSize,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> results =
            response.data!['results'] as List<dynamic>;
        return results
            .map((json) => Game.fromJson(json as Map<String, dynamic>))
            .toList();
      }

      throw const ApiException(message: 'Failed to fetch top rated games');
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<List<Game>> searchGames(String query, {int page = 1}) async {
    if (query.trim().isEmpty) return [];

    try {
      final Response<Map<String, dynamic>> response = await _dio.get(
        '/games',
        queryParameters: {
          'search': query,
          'page': page,
          'page_size': 20,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> results =
            response.data!['results'] as List<dynamic>;
        return results
            .map((json) => Game.fromJson(json as Map<String, dynamic>))
            .toList();
      }

      throw const ApiException(message: 'Search failed');
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Get game details by ID
  Future<Game> getGameDetails(int gameId) async {
    try {
      final Response<Map<String, dynamic>> response = await _dio.get(
        '/games/$gameId',
      );

      if (response.statusCode == 200 && response.data != null) {
        return Game.fromJson(response.data!);
      }

      throw const ApiException(message: 'Game not found');
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Get games by genre
  Future<List<Game>> getGamesByGenre(int genreId, {int page = 1}) async {
    try {
      final Response<Map<String, dynamic>> response = await _dio.get(
        '/games',
        queryParameters: {
          'genres': genreId,
          'page': page,
          'page_size': 20,
          'ordering': '-rating',
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> results =
            response.data!['results'] as List<dynamic>;
        return results
            .map((json) => Game.fromJson(json as Map<String, dynamic>))
            .toList();
      }

      throw const ApiException(message: 'Failed to fetch games');
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Get new releases
  Future<List<Game>> getNewReleases({int page = 1}) async {
    try {
      final now = DateTime.now();
      final threeMonthsAgo = now.subtract(const Duration(days: 90));
      final dateRange = '${_formatDate(threeMonthsAgo)},${_formatDate(now)}';

      final Response<Map<String, dynamic>> response = await _dio.get(
        '/games',
        queryParameters: {
          'dates': dateRange,
          'ordering': '-released',
          'page': page,
          'page_size': 20,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> results =
            response.data!['results'] as List<dynamic>;
        return results
            .map((json) => Game.fromJson(json as Map<String, dynamic>))
            .toList();
      }

      throw const ApiException(message: 'Failed to fetch new releases');
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Get upcoming games
  Future<List<Game>> getUpcomingGames({int page = 1}) async {
    try {
      final now = DateTime.now();
      final sixMonthsLater = now.add(const Duration(days: 180));
      final dateRange = '${_formatDate(now)},${_formatDate(sixMonthsLater)}';

      final Response<Map<String, dynamic>> response = await _dio.get(
        '/games',
        queryParameters: {
          'dates': dateRange,
          'ordering': 'released',
          'page': page,
          'page_size': 20,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> results =
            response.data!['results'] as List<dynamic>;
        return results
            .map((json) => Game.fromJson(json as Map<String, dynamic>))
            .toList();
      }

      throw const ApiException(message: 'Failed to fetch upcoming games');
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Get game trailers
  Future<List<Trailer>> getGameTrailers(int gameId) async {
    try {
      final Response<Map<String, dynamic>> response = await _dio.get(
        '/games/$gameId/movies',
      );

      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> results =
            response.data!['results'] as List<dynamic>;
        return results
            .map((json) => Trailer.fromJson(json as Map<String, dynamic>))
            .toList();
      }

      return [];
    } on DioException catch (e) {
      debugPrint('Error fetching trailers: ${e.message}');
      return [];
    }
  }

  /// Get game screenshots
  Future<List<Screenshot>> getGameScreenshots(int gameId) async {
    try {
      final Response<Map<String, dynamic>> response = await _dio.get(
        '/games/$gameId/screenshots',
      );

      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> results =
            response.data!['results'] as List<dynamic>;
        return results
            .map((json) => Screenshot.fromJson(json as Map<String, dynamic>))
            .toList();
      }

      return [];
    } on DioException catch (e) {
      debugPrint('Error fetching screenshots: ${e.message}');
      return [];
    }
  }

  /// Get similar games
  Future<List<Game>> getSimilarGames(int gameId) async {
    try {
      final Response<Map<String, dynamic>> response = await _dio.get(
        '/games/$gameId/suggested',
        queryParameters: {'page_size': 10},
      );

      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> results =
            response.data!['results'] as List<dynamic>;
        return results
            .map((json) => Game.fromJson(json as Map<String, dynamic>))
            .toList();
      }

      return [];
    } on DioException catch (e) {
      debugPrint('Error fetching similar games: ${e.message}');
      return [];
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// Get game reviews from backend
  Future<List<Review>> getGameReviews(int gameId) async {
    try {
      final Response<Map<String, dynamic>> response = await _backendDio.get(
        '/reviews/$gameId',
      );

      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> results = response.data!['data'] as List<dynamic>;
        return results
            .map((json) => Review.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return [];
    } on DioException catch (e) {
      debugPrint('Error fetching reviews: ${e.message}');
      return [];
    }
  }

  /// Submit review to backend
  Future<Review> submitReview(
      int gameId, String gameName, double rating, String content) async {
    try {
      // Get token from storage (assume GetStorage is available or pass it in)
      // For simplicity in this provider, we'll let the interceptor or caller handle auth
      // BUT GameProvider doesn't have direct access to StorageService here easily without Get.find
      // So ensuring headers are set.

      // Update: NetworkService usually handles tokens.
      // Here we will attach the token manually if needed or assume _backendDio
      // needs a token interceptor.
      // For now, let's fetch token from Get.find<StorageService>() if possible,
      // or rely on a global interceptor if one existed.
      // Since this is a specific provider, let's add the token header dynamically.

      // NOTE: Importing Get to find StorageService inside a Provider is actionable but coupled.
      // Better approach: The repository should probably handle the token, or we add an interceptor.
      // For speed, let's import Get and StorageService.

      final token = Get.find<StorageService>().getToken();

      final Response<Map<String, dynamic>> response = await _backendDio.post(
        '/reviews',
        data: {
          'game_id': gameId,
          'game_name': gameName,
          'rating': rating,
          'content': content,
        },
        options: Options(headers: {
          'Authorization': 'Bearer $token',
        }),
      );

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          response.data != null) {
        return Review.fromJson(response.data!['data']);
      }

      throw const ApiException(message: 'Failed to submit review');
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Exception _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkException(
            'Connection timed out. Please check your internet.');
      case DioExceptionType.connectionError:
        return const NetworkException('No internet connection.');
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        if (statusCode == 401) {
          return const ApiException(
              message: 'Invalid API key', statusCode: 401);
        } else if (statusCode == 404) {
          return const ApiException(
              message: 'Resource not found', statusCode: 404);
        } else if (statusCode == 429) {
          return const ApiException(
              message: 'Too many requests. Please wait.', statusCode: 429);
        }
        return ApiException(message: 'Server error', statusCode: statusCode);
      default:
        return ApiException(message: e.message ?? 'Unknown error');
    }
  }
}
