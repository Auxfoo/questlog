import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'dart:math';

/// A celebration overlay that shows confetti when a game is completed.
/// Respects the "Completion Animations" setting.
class CelebrationOverlay extends StatefulWidget {
  final Widget child;

  const CelebrationOverlay({
    super.key,
    required this.child,
  });

  /// Trigger celebration from anywhere in the app
  static void celebrate() {
    final controller = Get.find<CelebrationController>();
    controller.celebrate();
  }

  @override
  State<CelebrationOverlay> createState() => _CelebrationOverlayState();
}

class _CelebrationOverlayState extends State<CelebrationOverlay> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<CelebrationController>(
      init: CelebrationController(),
      builder: (controller) {
        return Stack(
          children: [
            widget.child,
            // Left confetti
            Align(
              alignment: Alignment.topLeft,
              child: ConfettiWidget(
                confettiController: controller.leftController,
                blastDirection: -pi / 4, // Diagonal right
                emissionFrequency: 0.05,
                numberOfParticles: 20,
                maxBlastForce: 30,
                minBlastForce: 10,
                gravity: 0.2,
                colors: const [
                  Color(0xFF34C759), // Sage green
                  Color(0xFF5AC8FA), // Blue
                  Color(0xFFFFD60A), // Yellow
                  Color(0xFFFF9F0A), // Orange
                  Color(0xFFFF375F), // Pink
                ],
              ),
            ),
            // Right confetti
            Align(
              alignment: Alignment.topRight,
              child: ConfettiWidget(
                confettiController: controller.rightController,
                blastDirection: -3 * pi / 4, // Diagonal left
                emissionFrequency: 0.05,
                numberOfParticles: 20,
                maxBlastForce: 30,
                minBlastForce: 10,
                gravity: 0.2,
                colors: const [
                  Color(0xFF34C759), // Sage green
                  Color(0xFF5AC8FA), // Blue
                  Color(0xFFFFD60A), // Yellow
                  Color(0xFFFF9F0A), // Orange
                  Color(0xFFFF375F), // Pink
                ],
              ),
            ),
            // Center burst
            Align(
              alignment: Alignment.center,
              child: ConfettiWidget(
                confettiController: controller.centerController,
                blastDirectionality: BlastDirectionality.explosive,
                emissionFrequency: 0.02,
                numberOfParticles: 30,
                maxBlastForce: 50,
                minBlastForce: 20,
                gravity: 0.15,
                colors: const [
                  Color(0xFF34C759), // Sage green
                  Color(0xFF5AC8FA), // Blue
                  Color(0xFFFFD60A), // Yellow
                  Color(0xFFFF9F0A), // Orange
                  Color(0xFFFF375F), // Pink
                  Colors.white,
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Controller for celebration animations
class CelebrationController extends GetxController {
  late ConfettiController leftController;
  late ConfettiController rightController;
  late ConfettiController centerController;

  final _box = GetStorage();

  @override
  void onInit() {
    super.onInit();
    leftController = ConfettiController(duration: const Duration(seconds: 3));
    rightController = ConfettiController(duration: const Duration(seconds: 3));
    centerController = ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void onClose() {
    leftController.dispose();
    rightController.dispose();
    centerController.dispose();
    super.onClose();
  }

  /// Check if celebrations are enabled in settings
  bool get isEnabled => _box.read('completion_animations') ?? true;

  /// Trigger the celebration animation
  void celebrate() {
    if (!isEnabled) return;

    // Play all confetti
    leftController.play();
    rightController.play();
    centerController.play();

    // Show congratulations snackbar
    Get.snackbar(
      '🎮 Game Completed!',
      'Congratulations on finishing your quest!',
      snackPosition: SnackPosition.TOP,
      backgroundColor: const Color(0xFF34C759),
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      icon: const Icon(Icons.celebration, color: Colors.white),
    );

    update();
  }
}
