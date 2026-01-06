import 'package:get/get.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/network_service.dart';
import '../../core/utils/storage_service.dart';
import '../models/library_item_model.dart';
import '../providers/library_provider.dart';

/// Repository for user's game library.
/// Implements cache-first pattern for offline support.
class LibraryRepository {
  LibraryRepository({required this.provider});

  final LibraryProvider provider;

  StorageService get _storage => Get.find<StorageService>();
  NetworkService get _network => Get.find<NetworkService>();

  /// Get user's library with offline fallback.
  Future<List<LibraryItem>> getLibrary() async {
    try {
      if (!_network.isConnected.value) {
        return _storage.getLibrary();
      }

      final items = await provider.getLibrary();
      await _storage.saveLibrary(items);
      return items;
    } on NetworkException {
      return _storage.getLibrary();
    } catch (e) {
      final cached = _storage.getLibrary();
      if (cached.isNotEmpty) return cached;
      rethrow;
    }
  }

  /// Add game to library
  Future<LibraryItem> addToLibrary({
    required int gameId,
    required String gameName,
    String? gameImage,
    required GameStatus status,
  }) async {
    final item = await provider.addToLibrary(
      gameId: gameId,
      gameName: gameName,
      gameImage: gameImage,
      status: status,
    );

    // Update local cache
    final cached = _storage.getLibrary();
    cached.add(item);
    await _storage.saveLibrary(cached);

    return item;
  }

  /// Update game progress
  Future<LibraryItem> updateProgress(String itemId, int progress) async {
    final item = await provider.updateProgress(itemId, progress);

    // Update local cache
    final cached = _storage.getLibrary();
    final index = cached.indexWhere((i) => i.id == itemId);
    if (index != -1) {
      cached[index] = item;
      await _storage.saveLibrary(cached);
    }

    return item;
  }

  /// Update game status
  Future<LibraryItem> updateStatus(String itemId, GameStatus status) async {
    final item = await provider.updateStatus(itemId, status);

    // Update local cache
    final cached = _storage.getLibrary();
    final index = cached.indexWhere((i) => i.id == itemId);
    if (index != -1) {
      cached[index] = item;
      await _storage.saveLibrary(cached);
    }

    return item;
  }

  /// Remove game from library
  Future<void> removeFromLibrary(String itemId) async {
    await provider.removeFromLibrary(itemId);

    // Update local cache
    final cached = _storage.getLibrary();
    cached.removeWhere((i) => i.id == itemId);
    await _storage.saveLibrary(cached);
  }

  /// Check if game is in library
  bool isInLibrary(int gameId) {
    final cached = _storage.getLibrary();
    return cached.any((item) => item.gameId == gameId);
  }

  /// Get library item by game ID
  LibraryItem? getLibraryItem(int gameId) {
    final cached = _storage.getLibrary();
    try {
      return cached.firstWhere((item) => item.gameId == gameId);
    } catch (_) {
      return null;
    }
  }
}
