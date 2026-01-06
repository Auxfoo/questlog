import 'package:get/get.dart';

import '../../../data/providers/library_provider.dart';
import '../../../data/repositories/library_repository.dart';
import '../controllers/library_controller.dart';

/// Binding for Library screen.
class LibraryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LibraryProvider>(() => LibraryProvider());

    Get.lazyPut<LibraryRepository>(
      () => LibraryRepository(provider: Get.find<LibraryProvider>()),
    );

    Get.lazyPut<LibraryController>(
      () => LibraryController(repository: Get.find<LibraryRepository>()),
      fenix: true,
    );
  }
}
