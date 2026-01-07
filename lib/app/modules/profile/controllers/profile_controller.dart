import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart'; // File Picker for Desktop
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/utils/storage_service.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/providers/auth_provider.dart';
import '../../library/controllers/library_controller.dart';

/// Profile Controller - Manages user profile and statistics.
class ProfileController extends GetxController {
  final StorageService _storage = Get.find<StorageService>();
  final AuthProvider _authProvider = AuthProvider();
  final _box = GetStorage();
  final ImagePicker _picker = ImagePicker();

  // Loading state
  final isUploading = false.obs;

  // User info
  final username = ''.obs;
  final email = ''.obs;
  final memberSince = Rxn<DateTime>();
  final profileImagePath = Rxn<String>();
  final profileImageUrl = Rxn<String>(); // For Supabase URLs
  final profileImageBytes = Rxn<Uint8List>(); // For web persistence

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

    // Force fetch latest profile from server
    _fetchLatestProfile();
  }

  /// Fetch latest user profile from server to ensure data is fresh
  Future<void> _fetchLatestProfile() async {
    try {
      final user = await _authProvider.getProfile();
      await _storage.saveUser(user);
      _loadUserInfo();
    } catch (e) {
      // debugPrint('[ProfileController] Failed to fetch latest profile: $e');
    }
  }

  void _loadUserInfo() {
    final user = _storage.getUser();
    if (user != null) {
      username.value = user.username;
      email.value = user.email;
      memberSince.value = user.createdAt;

      // Load avatar from user profile (database)
      if (user.avatarUrl != null && user.avatarUrl!.isNotEmpty) {
        _loadAvatarFromUrl(user.avatarUrl!);
      }
    } else {
      username.value = 'Guest';
      email.value = '';
    }
  }

  /// Load avatar from data URI (from database)
  void _loadAvatarFromUrl(String avatarUrl) {
    try {
      if (avatarUrl.startsWith('data:')) {
        // Parse data URI: data:image/png;base64,<base64data>
        final base64Part = avatarUrl.split(',').last;
        profileImageBytes.value = base64Decode(base64Part);
        profileImageUrl.value = null; // Clear URL if using base64
      } else if (avatarUrl.startsWith('http')) {
        // Handle standard HTTP URLs (Supabase)
        profileImageUrl.value = avatarUrl;
        profileImageBytes.value = null; // Clear bytes if using URL
      }
    } catch (e) {
      // Failed to decode, ignore
      debugPrint('Failed to decode avatar: $e');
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
    // If we already have a Supabase URL from user info, don't load legacy local data
    if (profileImageUrl.value != null) return;

    // First try loading from user profile (database - already handled in _loadUserInfo)
    // Then fallback to local storage for offline/guest mode
    if (profileImageBytes.value == null) {
      final base64Image = _box.read<String>('profile_image_base64');
      if (base64Image != null && base64Image.isNotEmpty) {
        try {
          profileImageBytes.value = base64Decode(base64Image);
        } catch (e) {
          // If decode fails, clear the stored data
          _box.remove('profile_image_base64');
        }
      }
    }

    // Also load path for native platforms (fallback)
    profileImagePath.value = _box.read<String>('profile_image_path');
  }

  /// Pick profile image
  /// [useFilePicker] forces using the system file picker instead of the gallery
  // Pick and Upload to Supabase Storage
  Future<void> pickProfileImage({bool useFilePicker = false}) async {
    try {
      Uint8List? imageBytes;

      // 1. Pick Image
      if (kIsWeb) {
        final XFile? image = await _picker.pickImage(
          source: ImageSource.gallery,
          maxWidth: 800,
          maxHeight: 800,
          imageQuality: 85,
        );
        if (image != null) imageBytes = await image.readAsBytes();
      } else if (GetPlatform.isDesktop || useFilePicker) {
        final result = await FilePicker.platform.pickFiles(
          type: FileType.image,
          allowMultiple: false,
          withData: true,
        );
        if (result != null) imageBytes = result.files.single.bytes;
      } else {
        final XFile? image = await _picker.pickImage(
          source: ImageSource.gallery,
          maxWidth: 800,
          maxHeight: 800,
          imageQuality: 85,
        );
        if (image != null) imageBytes = await image.readAsBytes();
      }

      // 2. Upload to Supabase Storage
      if (imageBytes != null) {
        isUploading.value = true;
        profileImageBytes.value = imageBytes; // Show immediate preview

        try {
          final currentUser = _storage.getUser();
          if (currentUser == null) throw Exception('User not logged in');

          final fileName =
              '${currentUser.id}/${DateTime.now().millisecondsSinceEpoch}.jpg';

          // Upload
          await Supabase.instance.client.storage.from('avatars').uploadBinary(
                fileName,
                imageBytes,
                fileOptions:
                    const FileOptions(contentType: 'image/jpeg', upsert: true),
              );

          // Get Public URL
          final publicUrl = Supabase.instance.client.storage
              .from('avatars')
              .getPublicUrl(fileName);

          // Update Backend
          final updatedUser = await _authProvider.updateAvatar(publicUrl);
          await _storage.saveUser(updatedUser);

          // Update local state immediately
          profileImageUrl.value = publicUrl;
          profileImageBytes.value = null; // Prefer URL over bytes now

          // Clear legacy local storage to prevent conflicts
          _box.remove('profile_image_base64');
          _box.remove('profile_image_path');

          _loadUserInfo();

          Get.snackbar('Success', 'Profile picture updated');
        } on StorageException catch (e) {
          if (e.statusCode == '403') {
            Get.snackbar('Permission Denied',
                'Upload failed. Please check Supabase RLS policies.');
          } else {
            Get.snackbar('Upload Error', e.message);
          }
        } catch (e) {
          Get.snackbar('Error', 'Upload failed: $e');
        } finally {
          isUploading.value = false;
        }
      }
    } catch (e) {
      isUploading.value = false;
      Get.snackbar('Error', 'Failed to pick image: $e');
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
        isUploading.value = true;
        final imageBytes = await image.readAsBytes();

        // Update UI immediately
        profileImageBytes.value = imageBytes;

        // Upload to backend
        final base64String = base64Encode(imageBytes);
        try {
          final updatedUser = await _authProvider.updateAvatar(base64String);
          _storage.saveUser(updatedUser);

          _box.write('profile_image_base64', base64String);
          profileImagePath.value = image.path;
          _box.write('profile_image_path', image.path);

          Get.snackbar(
            'Profile Updated',
            'Your profile picture has been saved',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green.withValues(alpha: 0.9),
            colorText: Colors.white,
          );
        } catch (e) {
          _box.write('profile_image_base64', base64String);
          Get.snackbar(
            'Saved Locally',
            'Profile picture saved locally',
            snackPosition: SnackPosition.BOTTOM,
          );
        } finally {
          isUploading.value = false;
        }
      }
    } catch (e) {
      isUploading.value = false;
      Get.snackbar(
        'Error',
        'Failed to take photo',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Remove profile image
  Future<void> removeProfileImage() async {
    try {
      isUploading.value = true;

      // Remove from backend
      try {
        final updatedUser = await _authProvider.updateAvatar(null);
        _storage.saveUser(updatedUser);
      } catch (e) {
        // Server unavailable, continue with local removal
      }

      // Clear local data
      profileImagePath.value = null;
      profileImageBytes.value = null;
      _box.remove('profile_image_path');
      _box.remove('profile_image_base64');

      Get.snackbar(
        'Photo Removed',
        'Your profile picture has been removed',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isUploading.value = false;
    }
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
            if (profileImagePath.value != null ||
                profileImageBytes.value != null)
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
      libraryController.fetchLibrary();
    } catch (e) {
      _loadStatsFromStorage();
    }
  }
}
