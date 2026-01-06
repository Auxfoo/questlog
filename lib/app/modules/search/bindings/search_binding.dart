import 'package:get/get.dart';

import '../../../data/providers/game_provider.dart';
import '../../../data/repositories/game_repository.dart';
import '../controllers/search_controller.dart';

/// Binding for Search screen.
class SearchBinding extends Bindings {
  @override
  void dependencies() {
    // Reuse provider if already exists, create new otherwise
    if (!Get.isRegistered<GameProvider>()) {
      Get.lazyPut<GameProvider>(() => GameProvider());
    }

    if (!Get.isRegistered<GameRepository>()) {
      Get.lazyPut<GameRepository>(
        () => GameRepository(provider: Get.find<GameProvider>()),
      );
    }

    Get.lazyPut<SearchController>(
      () => SearchController(repository: Get.find<GameRepository>()),
    );
  }
}
