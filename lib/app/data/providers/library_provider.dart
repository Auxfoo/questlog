import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;

import '../../core/constants/api_constants.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/storage_service.dart';
import '../models/library_item_model.dart';

/// Provider for library API calls to custom backend.
class LibraryProvider {
  LibraryProvider() {
    _dio = Dio(BaseOptions(
      baseUrl: ApiConstants.backendBaseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      headers: {
        'Content-Type': 'application/json',
      },
    ));

    // Add auth token interceptor
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        try {
          final storage = Get.find<StorageService>();
          final token = storage.getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
        } catch (e) {
          // StorageService not available
        }
        return handler.next(options);
      },
    ));
  }

  late final Dio _dio;

  /// Get user's library
  Future<List<LibraryItem>> getLibrary() async {
    try {
      final Response<Map<String, dynamic>> response = await _dio.get(
        ApiConstants.library,
      );

      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> data = response.data!['data'] as List<dynamic>;
        return data
            .map((json) => LibraryItem.fromJson(json as Map<String, dynamic>))
            .toList();
      }

      throw Exception('Failed to fetch library');
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Add game to library
  Future<LibraryItem> addToLibrary({
    required int gameId,
    required String gameName,
    String? gameImage,
    required GameStatus status,
  }) async {
    try {
      final Response<Map<String, dynamic>> response = await _dio.post(
        ApiConstants.library,
        data: {
          'game_id': gameId,
          'game_name': gameName,
          'game_image': gameImage,
          'status': status.value,
          'progress': 0,
        },
      );

      if (response.statusCode == 201 && response.data != null) {
        return LibraryItem.fromJson(
            response.data!['data'] as Map<String, dynamic>);
      }

      throw Exception('Failed to add game to library');
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Update game progress
  Future<LibraryItem> updateProgress(String itemId, int progress) async {
    try {
      final Response<Map<String, dynamic>> response = await _dio.patch(
        '${ApiConstants.library}/$itemId/progress',
        data: {'progress': progress},
      );

      if (response.statusCode == 200 && response.data != null) {
        return LibraryItem.fromJson(
            response.data!['data'] as Map<String, dynamic>);
      }

      throw Exception('Failed to update progress');
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Update game status
  Future<LibraryItem> updateStatus(String itemId, GameStatus status) async {
    try {
      final Response<Map<String, dynamic>> response = await _dio.patch(
        '${ApiConstants.library}/$itemId/status',
        data: {'status': status.value},
      );

      if (response.statusCode == 200 && response.data != null) {
        return LibraryItem.fromJson(
            response.data!['data'] as Map<String, dynamic>);
      }

      throw Exception('Failed to update status');
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Remove game from library
  Future<void> removeFromLibrary(String itemId) async {
    try {
      final Response<dynamic> response = await _dio.delete(
        '${ApiConstants.library}/$itemId',
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to remove game');
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Exception _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return Exception('Connection timed out.');
      case DioExceptionType.connectionError:
        return Exception('Cannot connect to server. Is the backend running?');
      case DioExceptionType.badResponse:
        final data = e.response?.data;
        String message = 'Server error';

        if (data is Map<String, dynamic> && data['message'] != null) {
          message = data['message'] as String;
        }

        return Exception(message);
      default:
        return Exception(e.message ?? 'Unknown error');
    }
  }
}
