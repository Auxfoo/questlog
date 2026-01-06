import 'package:file_picker/file_picker.dart'; // File Picker for Desktop
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/utils/storage_service.dart';
import '../../../core/constants/app_constants.dart';
import '../../library/controllers/library_controller.dart';

/// Profile Controller - Manages user profile and statistics.
class ProfileController extends GetxController {
  final StorageService _storage = Get.find<StorageService>();
  final _box = GetStorage();
  final ImagePicker _picker = ImagePicker();

  // User info
  final username = ''.obs;
  final email = ''.obs;
  final memberSince = Rxn<DateTime>();
  final profileImagePath = Rxn<String>();

  // Statistics
  final totalGames = 0.obs;
  final playingCount = 0.obs;
  final completedCount = 0.obs;
  final backlogCount = 0.obs;
  final droppedCount = 0.obs;

  // Computed
  double get completionRate {
    if (totalGames.value == 0) return 0;
    return (completedCount.value / totalGames.value) * 100;
  }

  @override
  void onInit() {
    super.onInit();
    _loadUserInfo();
    _loadProfileImage();

    // Listen to LibraryController for real-time stats
    // We use a slight delay or try-catch to ensure LibraryController is ready
    // since they are siblings in HomeBinding.
    try {
      final libraryController = Get.find<LibraryController>();

      // Initial load
      _calculateStats(libraryController.allItems);

      // Listen for changes
      ever(libraryController.allItems, (items) {
        _calculateStats(items);
      });
    } catch (e) {
      // Fallback if LibraryController not found (shouldn't happen in Home)
      _loadStatsFromStorage();
    }
  }

  void _loadUserInfo() {
    final user = _storage.getUser();
    if (user != null) {
      username.value = user.username;
      email.value = user.email;
      memberSince.value = user.createdAt;
    } else {
      username.value = 'Guest';
      email.value = '';
    }
  }

  void _calculateStats(List<dynamic> library) {
    totalGames.value = library.length;
    playingCount.value =
        library.where((g) => g.status == GameStatus.playing).length;
    completedCount.value =
        library.where((g) => g.status == GameStatus.completed).length;
    backlogCount.value =
        library.where((g) => g.status == GameStatus.backlog).length;
    droppedCount.value =
        library.where((g) => g.status == GameStatus.dropped).length;
  }

  void _loadStatsFromStorage() {
    final library = _storage.getLibrary();
    _calculateStats(library);
  }

  void _loadProfileImage() {
    profileImagePath.value = _box.read<String>('profile_image_path');
  }

  /// Pick profile image
  /// [useFilePicker] forces using the system file picker instead of the gallery
  Future<void> pickProfileImage({bool useFilePicker = false}) async {
    try {
      String? imagePath;

      if (GetPlatform.isDesktop || useFilePicker) {
        // Desktop OR Forced File Picker: Use FilePicker
        final result = await FilePicker.platform.pickFiles(
          type: FileType.image,
          allowMultiple: false,
        );

        if (result != null && result.files.single.path != null) {
          imagePath = result.files.single.path;
        }
      } else {
        // Mobile Default: Use ImagePicker
        final XFile? image = await _picker.pickImage(
          source: ImageSource.gallery,
          maxWidth: 512,
          maxHeight: 512,
          imageQuality: 85,
        );
        if (image != null) imagePath = image.path;
      }

      if (imagePath != null) {
        profileImagePath.value = imagePath;
        _box.write('profile_image_path', imagePath);

        Get.snackbar(
          'Profile Updated',
          'Your profile picture has been changed',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to pick image: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Take photo with camera
  Future<void> takePhoto() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );

      if (image != null) {
        profileImagePath.value = image.path;
        _box.write('profile_image_path', image.path);

        Get.snackbar(
          'Profile Updated',
          'Your profile picture has been changed',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to take photo',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Remove profile image
  void removeProfileImage() {
    profileImagePath.value = null;
    _box.remove('profile_image_path');
  }

// ...
  /// Show avatar picker dialog
  void showAvatarOptions() {
    Get.bottomSheet(
      Container(
        // ... decoration...
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Get.theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ... handle bar ...
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade400,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Change Profile Picture',
              style: Get.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 24),

            // Option 1: Gallery (Mobile Only)
            if (!GetPlatform.isDesktop)
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.blue,
                  child: Icon(Icons.photo_library, color: Colors.white),
                ),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Get.back();
                  pickProfileImage(useFilePicker: false);
                },
              ),

            // Option 2: Browse Files (PC or specific file on Mobile)
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Colors.orange,
                child: Icon(Icons.folder_open, color: Colors.white),
              ),
              title: Text(GetPlatform.isDesktop
                  ? 'Choose from Computer'
                  : 'Browse Files'),
              onTap: () {
                Get.back();
                pickProfileImage(useFilePicker: true);
              },
            ),

            // Option 3: Camera
            if (!GetPlatform.isDesktop)
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.green,
                  child: Icon(Icons.camera_alt, color: Colors.white),
                ),
                title: const Text('Take a Photo'),
                onTap: () {
                  Get.back();
                  takePhoto();
                },
              ),

            // Start of existing remove/end code
            if (profileImagePath.value != null)
// ...
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.red,
                  child: Icon(Icons.delete, color: Colors.white),
                ),
                title: const Text('Remove Photo'),
                onTap: () {
                  Get.back();
                  removeProfileImage();
                },
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  /// Refresh stats
  void refreshStats() {
    try {
      final libraryController = Get.find<LibraryController>();
      libraryController.fetchLibrary(); // Refresh source
      // Listener will handle stats update
    } catch (e) {
      _loadStatsFromStorage();
    }
  }
}
