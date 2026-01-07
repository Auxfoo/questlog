import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/game_model.dart';
import '../../../data/repositories/game_repository.dart';
import '../../../routes/app_routes.dart';

/// Controller for the Search screen.
/// Implements debounced search to prevent API spam.
class SearchController extends GetxController {
  SearchController({required this.repository});

  final GameRepository repository;

  // ═══════════════════════════════════════════════════════════════
  // TEXT CONTROLLERS
  // ═══════════════════════════════════════════════════════════════

  final TextEditingController searchTextController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();

  // ═══════════════════════════════════════════════════════════════
  // OBSERVABLE STATE
  // ═══════════════════════════════════════════════════════════════

  final RxString searchQuery = ''.obs;
  final RxList<Game> searchResults = <Game>[].obs;
  final RxBool isSearching = false.obs;
  final RxBool hasSearched = false.obs;
  final RxString errorMessage = ''.obs;

  // ═══════════════════════════════════════════════════════════════
  // WORKERS (Reactive Side Effects)
  // ═══════════════════════════════════════════════════════════════

  late Worker _debounceWorker;

  @override
  void onInit() {
    super.onInit();

    // Debounce: Wait 500ms after user stops typing before searching
    _debounceWorker = debounce<String>(
      searchQuery,
      _performSearch,
      time: const Duration(milliseconds: 500),
    );

    // Sync text field with observable
    searchTextController.addListener(() {
      searchQuery.value = searchTextController.text;
    });

    // Check if arguments were passed (e.g., from "See all" button)
    final args = Get.arguments;
    if (args != null && args is Map<String, dynamic> && args['query'] != null) {
      final initialQuery = args['query'] as String;
      searchTextController.text = initialQuery;
      searchQuery.value = initialQuery;
      // Trigger immediate search for the category
      _performSearch(initialQuery);
    } else {
      // Auto-focus search field only if no pre-filled query
      WidgetsBinding.instance.addPostFrameCallback((_) {
        searchFocusNode.requestFocus();
      });
    }
  }

  @override
  void onClose() {
    _debounceWorker.dispose();
    searchTextController.dispose();
    searchFocusNode.dispose();
    super.onClose();
  }

  // ═══════════════════════════════════════════════════════════════
  // PRIVATE METHODS
  // ═══════════════════════════════════════════════════════════════

  Future<void> _performSearch(String query) async {
    if (query.trim().isEmpty) {
      searchResults.clear();
      hasSearched.value = false;
      errorMessage.value = '';
      return;
    }

    isSearching.value = true;
    hasSearched.value = true;
    errorMessage.value = '';

    try {
      final results = await repository.searchGames(query);
      searchResults.assignAll(results);
    } catch (e) {
      errorMessage.value = 'Failed to search. Please try again.';
      Get.snackbar(
        'Search Error',
        'Failed to search games. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSearching.value = false;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // PUBLIC METHODS
  // ═══════════════════════════════════════════════════════════════

  /// Clear search
  void clearSearch() {
    searchTextController.clear();
    searchQuery.value = '';
    searchResults.clear();
    hasSearched.value = false;
    errorMessage.value = '';
    searchFocusNode.requestFocus();
  }

  /// Navigate to game detail
  void openGameDetail(Game game) {
    Get.toNamed(
      AppRoutes.gameDetail,
      arguments: {'gameId': game.id, 'game': game},
    );
  }

  /// Submit search (for keyboard action)
  void submitSearch() {
    if (searchQuery.value.trim().isNotEmpty) {
      _performSearch(searchQuery.value);
    }
  }
}
