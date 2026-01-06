import 'package:get/get.dart';

import '../../../data/providers/game_provider.dart';
import '../../../data/repositories/game_repository.dart';
import '../../../data/providers/library_provider.dart';
import '../../../data/repositories/library_repository.dart';
import '../controllers/home_controller.dart';
import '../../search/controllers/search_controller.dart';
import '../../library/controllers/library_controller.dart';
import '../../profile/controllers/profile_controller.dart';

/// Binding for Home screen.
class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<GameProvider>(() => GameProvider());

    Get.lazyPut<GameRepository>(
      () => GameRepository(provider: Get.find<GameProvider>()),
    );
    // HLTB Service removed
    Get.lazyPut<HomeController>(
      () => HomeController(repository: Get.find<GameRepository>()),
      fenix: true,
    );

    // Search dependencies
    Get.lazyPut<SearchController>(
      () => SearchController(repository: Get.find<GameRepository>()),
    );

    // Library dependencies
    Get.lazyPut<LibraryProvider>(() => LibraryProvider());
    Get.lazyPut<LibraryRepository>(
      () => LibraryRepository(provider: Get.find<LibraryProvider>()),
    );
    Get.lazyPut<LibraryController>(
      () => LibraryController(repository: Get.find<LibraryRepository>()),
    );

    // Profile dependencies
    Get.lazyPut<ProfileController>(() => ProfileController());
  }
}
