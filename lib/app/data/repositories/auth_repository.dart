import 'package:get/get.dart';

import '../../core/utils/storage_service.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';

/// Repository for authentication operations.
class AuthRepository {
  AuthRepository({required this.provider});

  final AuthProvider provider;

  StorageService get _storage => Get.find<StorageService>();

  /// Register new user
  Future<User> register({
    required String email,
    required String password,
    required String username,
  }) async {
    final data = await provider.register(
      email: email,
      password: password,
      username: username,
    );

    // Save token and user
    final token = data['token'] as String?;
    if (token != null) {
      await _storage.saveToken(token);
    }

    final user = User.fromJson(data);
    await _storage.saveUser(user);

    return user;
  }

  /// Login user
  Future<User> login({
    required String email,
    required String password,
  }) async {
    final data = await provider.login(
      email: email,
      password: password,
    );

    // Save token and user
    final token = data['token'] as String?;
    if (token != null) {
      await _storage.saveToken(token);
    }

    final user = User.fromJson(data);
    await _storage.saveUser(user);

    return user;
  }

  /// Get current user profile
  Future<User> getProfile() async {
    return provider.getProfile();
  }

  /// Check if user is authenticated
  bool get isAuthenticated => _storage.isAuthenticated;

  /// Get cached user
  User? get currentUser => _storage.getUser();

  /// Logout user
  Future<void> logout() async {
    await _storage.removeToken();
    await _storage.removeUser();
    await _storage.clearCache();
  }
}
