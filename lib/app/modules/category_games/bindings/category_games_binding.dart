import 'package:get/get.dart';

import '../../../data/repositories/game_repository.dart';
import '../controllers/category_games_controller.dart';

/// Binding for the Category Games screen.
class CategoryGamesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CategoryGamesController>(
      () => CategoryGamesController(repository: Get.find<GameRepository>()),
    );
  }
}
