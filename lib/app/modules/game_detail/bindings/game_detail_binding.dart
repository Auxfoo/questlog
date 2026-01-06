import 'package:get/get.dart';

import '../../../data/providers/game_provider.dart';
import '../../../data/providers/library_provider.dart';
import '../../../data/repositories/game_repository.dart';
import '../../../data/repositories/library_repository.dart';
import '../controllers/game_detail_controller.dart';

/// Binding for Game Detail screen.
class GameDetailBinding extends Bindings {
  @override
  void dependencies() {
    // Reuse providers if already registered
    if (!Get.isRegistered<GameProvider>()) {
      Get.lazyPut<GameProvider>(() => GameProvider());
    }

    if (!Get.isRegistered<GameRepository>()) {
      Get.lazyPut<GameRepository>(
        () => GameRepository(provider: Get.find<GameProvider>()),
      );
    }

    if (!Get.isRegistered<LibraryProvider>()) {
      Get.lazyPut<LibraryProvider>(() => LibraryProvider());
    }

    if (!Get.isRegistered<LibraryRepository>()) {
      Get.lazyPut<LibraryRepository>(
        () => LibraryRepository(provider: Get.find<LibraryProvider>()),
      );
    }

    Get.lazyPut<GameDetailController>(
      () => GameDetailController(
        gameRepository: Get.find<GameRepository>(),
        libraryRepository: Get.find<LibraryRepository>(),
      ),
    );
  }
}
