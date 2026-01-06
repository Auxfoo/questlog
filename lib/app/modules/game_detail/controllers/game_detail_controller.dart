import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:chewie/chewie.dart';
import 'package:video_player/video_player.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/game_model.dart';
import '../../../data/models/trailer_model.dart';
import '../../../data/models/review_model.dart';
import '../../../core/widgets/fullscreen_gallery.dart'; // For gallery
import '../../../data/models/library_item_model.dart';
import '../../../data/repositories/game_repository.dart';
import '../../../data/repositories/library_repository.dart';
import '../../library/controllers/library_controller.dart';

/// Controller for Game Detail screen.
class GameDetailController extends GetxController {
  GameDetailController({
    required this.gameRepository,
    required this.libraryRepository,
  });

  final GameRepository gameRepository;
  final LibraryRepository libraryRepository;

  // ═══════════════════════════════════════════════════════════════
  // OBSERVABLE STATE
  // ═══════════════════════════════════════════════════════════════

  final Rx<Game?> game = Rx<Game?>(null);
  final RxBool isLoading = true.obs;
  final RxBool isAddingToLibrary = false.obs;
  final RxBool isInLibrary = false.obs;
  final Rx<LibraryItem?> libraryItem = Rx<LibraryItem?>(null);
  final RxString errorMessage = ''.obs;

  final RxList<Trailer> trailers = <Trailer>[].obs;
  final RxList<Screenshot> screenshots = <Screenshot>[].obs;
  final RxList<Game> similarGames = <Game>[].obs;
  // HLTB removed
  // HLTB removed
  final Rx<ChewieController?> chewieController = Rx<ChewieController?>(null);
  VideoPlayerController? _videoPlayerController;

  // Reviews
  final RxList<Review> reviews = <Review>[].obs;
  final RxBool isLoadingReviews = false.obs;
  final RxBool isSubmittingReview = false.obs;

  // ═══════════════════════════════════════════════════════════════
  // LIFECYCLE
  // ═══════════════════════════════════════════════════════════════

  @override
  void onInit() {
    super.onInit();
    _loadGame();
  }

  @override
  void onClose() {
    _disposeVideoPlayer();
    super.onClose();
  }

  // ═══════════════════════════════════════════════════════════════
  // PRIVATE METHODS
  // ═══════════════════════════════════════════════════════════════

  void _loadGame() {
    final args = Get.arguments as Map<String, dynamic>?;

    if (args == null) {
      errorMessage.value = 'No game data provided';
      isLoading.value = false;
      return;
    }

    // Check if game was passed directly
    if (args.containsKey('game') && args['game'] != null) {
      game.value = args['game'] as Game;
      if (game.value!.screenshots.isNotEmpty) {
        screenshots.assignAll(game.value!.screenshots);
      }
      _checkLibraryStatus();
      isLoading.value = false;

      // Fetch full details and extras in background
      _fetchGameDetails(args['gameId'] as int);
    } else if (args.containsKey('gameId')) {
      _fetchGameDetails(args['gameId'] as int);
    }
  }

  Future<void> _fetchGameDetails(int gameId) async {
    try {
      // 1. Fetch details
      final fetchedGame = await gameRepository.getGameDetails(gameId);

      // Preserve existing screenshots if new object lacks them
      if (fetchedGame.screenshots.isEmpty &&
          game.value?.screenshots.isNotEmpty == true) {
        game.value = fetchedGame.copyWith(screenshots: game.value!.screenshots);
      } else {
        game.value = fetchedGame;
      }

      _checkLibraryStatus();

      // 2. Fetch Extras (Trailers & Similar) in parallel
      await Future.wait([
        _fetchTrailers(gameId),
        _fetchScreenshots(gameId),
        _fetchScreenshots(gameId),
        _fetchSimilarGames(gameId),
        _fetchTrailers(gameId),
        _fetchScreenshots(gameId),
        _fetchScreenshots(gameId),
        _fetchSimilarGames(gameId),
        _fetchReviews(gameId),
      ]);
    } catch (e) {
      if (game.value == null) {
        errorMessage.value = 'Failed to load game details';
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _fetchTrailers(int gameId) async {
    try {
      final results = await gameRepository.getGameTrailers(gameId);
      trailers.assignAll(results);

      if (results.isNotEmpty) {
        _initializeVideoPlayer(results.first.videoUrl);
      }
    } catch (e) {
      debugPrint('Error loading trailers: $e');
    }
  }

  Future<void> _fetchScreenshots(int gameId) async {
    try {
      final results = await gameRepository.getGameScreenshots(gameId);
      if (results.isNotEmpty) {
        screenshots.assignAll(results);
      } else {
        // Keep existing if API returns empty
        debugPrint('No high-res screenshots found on API');
      }
    } catch (e) {
      debugPrint('Error loading screenshots: $e');
      // On error, we keep whatever we initialized with
    }
  }

  Future<void> _fetchSimilarGames(int gameId) async {
    try {
      final results = await gameRepository.getSimilarGames(gameId);
      similarGames.assignAll(results);
    } catch (e) {
      debugPrint('Error loading similar games: $e');
    }
  }

  Future<void> _fetchReviews(int gameId) async {
    isLoadingReviews.value = true;
    try {
      final results = await gameRepository.getGameReviews(gameId);
      reviews.assignAll(results);
    } catch (e) {
      debugPrint('Error loading reviews: $e');
    } finally {
      isLoadingReviews.value = false;
    }
  }

  Future<void> submitReview(double rating, String content) async {
    if (game.value == null) return;

    isSubmittingReview.value = true;
    try {
      final review = await gameRepository.submitReview(
        game.value!.id,
        game.value!.name,
        rating,
        content,
      );

      // Upsert local
      final index = reviews.indexWhere((r) => r.userId == review.userId);
      if (index >= 0) {
        reviews[index] = review;
      } else {
        reviews.insert(0, review);
      }

      Get.back(); // Close bottom sheet
      Get.snackbar(
        'Review Posted! ✍️',
        'Your thoughts have been shared.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade600,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to post review: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
      );
    } finally {
      isSubmittingReview.value = false;
    }
  }

  Future<void> _initializeVideoPlayer(String url) async {
    if (url.isEmpty) return;

    try {
      _videoPlayerController = VideoPlayerController.networkUrl(Uri.parse(url));
      await _videoPlayerController!.initialize();

      chewieController.value = ChewieController(
        videoPlayerController: _videoPlayerController!,
        autoPlay: false,
        looping: false,
        aspectRatio: _videoPlayerController!.value.aspectRatio,
        allowFullScreen: true,
        allowMuting: true,
        errorBuilder: (context, errorMessage) {
          return Center(
            child: Text(
              'Error playing video',
              style: TextStyle(color: Colors.white),
            ),
          );
        },
      );
    } catch (e) {
      debugPrint('Video initialization error: $e');
    }
  }

  void _disposeVideoPlayer() {
    _videoPlayerController?.dispose();
    chewieController.value?.dispose();
    _videoPlayerController = null;
    chewieController.value = null;
  }

  void _checkLibraryStatus() {
    if (game.value != null) {
      isInLibrary.value = libraryRepository.isInLibrary(game.value!.id);
      libraryItem.value = libraryRepository.getLibraryItem(game.value!.id);
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // PUBLIC METHODS
  // ═══════════════════════════════════════════════════════════════

  /// Navigate to another game details
  void openGameDetails(Game game) {
    // Prevent navigation stack loop if tapping same game
    if (game.id == this.game.value?.id) return;

    Get.toNamed(
      '/game/${game.id}',
      arguments: {'gameId': game.id, 'game': game},
      preventDuplicates: false,
    );
  }

  /// Open full screen gallery
  void openGallery(int initialIndex) {
    Get.to(
      () => FullScreenGallery(
        images: screenshots.map((s) => s.image).toList(),
        initialIndex: initialIndex,
      ),
      fullscreenDialog: true,
      transition: Transition.zoom,
    );
  }

  /// Add game to library with selected status
  Future<void> addToLibrary(GameStatus status) async {
    if (game.value == null) return;

    isAddingToLibrary.value = true;

    try {
      final item = await libraryRepository.addToLibrary(
        gameId: game.value!.id,
        gameName: game.value!.name,
        gameImage: game.value!.backgroundImage,
        status: status,
      );

      isInLibrary.value = true;
      libraryItem.value = item;

      // Refresh library list if controller is active
      if (Get.isRegistered<LibraryController>()) {
        Get.find<LibraryController>().fetchLibrary();
      }

      Get.snackbar(
        'Added to Library! 🎮',
        '${game.value!.name} added to ${status.displayName}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade400,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to add to library: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
      );
    } finally {
      isAddingToLibrary.value = false;
    }
  }

  /// Show add to library dialog
  void showAddToLibraryDialog() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Get.theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade400,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Add to Library',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              game.value?.name ?? '',
              style: TextStyle(color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            _buildStatusOption(
              GameStatus.playing,
              Icons.play_circle_outline,
              'I\'m playing this now',
            ),
            _buildStatusOption(
              GameStatus.backlog,
              Icons.bookmark_outline,
              'Add to my backlog',
            ),
            _buildStatusOption(
              GameStatus.completed,
              Icons.check_circle_outline,
              'I\'ve already completed it',
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusOption(GameStatus status, IconData icon, String subtitle) {
    return ListTile(
      leading: Icon(icon, size: 28),
      title: Text(status.displayName),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      onTap: () {
        Get.back();
        addToLibrary(status);
      },
    );
  }

  /// Retry loading
  void retry() {
    isLoading.value = true;
    errorMessage.value = '';
    _loadGame();
  }
}
