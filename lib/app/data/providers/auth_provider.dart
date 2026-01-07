import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;

import '../../core/constants/api_constants.dart';
import '../../core/utils/storage_service.dart';
import '../models/user_model.dart';

/// Provider for authentication API calls to custom backend.
class AuthProvider {
  AuthProvider() {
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
      onError: (error, handler) {
        if (error.response?.statusCode == 401) {
          // Token expired - clear auth data
          try {
            final storage = Get.find<StorageService>();
            storage.removeToken();
            storage.removeUser();
          } catch (e) {
            // StorageService not available
          }
        }
        return handler.next(error);
      },
    ));
  }

  late final Dio _dio;

  /// Register a new user
  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String username,
  }) async {
    try {
      final Response<Map<String, dynamic>> response = await _dio.post(
        ApiConstants.register,
        data: {
          'email': email,
          'password': password,
          'username': username,
        },
      );

      if (response.statusCode == 201 && response.data != null) {
        return response.data!['data'] as Map<String, dynamic>;
      }

      throw Exception('Registration failed');
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Login user
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final Response<Map<String, dynamic>> response = await _dio.post(
        ApiConstants.login,
        data: {
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        return response.data!['data'] as Map<String, dynamic>;
      }

      throw Exception('Login failed');
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Get current user profile
  Future<User> getProfile() async {
    try {
      final Response<Map<String, dynamic>> response = await _dio.get(
        ApiConstants.profile,
      );

      if (response.statusCode == 200 && response.data != null) {
        return User.fromJson(response.data!['data'] as Map<String, dynamic>);
      }

      throw Exception('Failed to get profile');
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Update user avatar
  /// [avatarBase64] - Base64 encoded image data, or null to remove avatar
  Future<User> updateAvatar(String? avatarBase64) async {
    try {
      final Response<Map<String, dynamic>> response = await _dio.patch(
        '/auth/avatar',
        data: {
          'avatar_base64': avatarBase64,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        return User.fromJson(response.data!['data'] as Map<String, dynamic>);
      }

      throw Exception('Failed to update avatar');
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Exception _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return Exception('Connection timed out. Please check your internet.');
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
