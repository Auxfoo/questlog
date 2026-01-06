import 'package:get/get.dart';
import '../controllers/settings_controller.dart';

/// Settings module bindings.
class SettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SettingsController>(() => SettingsController());
  }
}
