import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/repositories/auth_repository.dart';
import '../../../routes/app_routes.dart';

/// Controller for authentication screens.
class AuthController extends GetxController {
  AuthController({required this.repository});

  final AuthRepository repository;

  // Form controllers
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final TextEditingController usernameController = TextEditingController();

  // Observable state
  final RxBool isLoading = false.obs;
  final RxBool obscurePassword = true.obs;
  final RxBool obscureConfirmPassword = true.obs;
  final RxString errorMessage = ''.obs;

  // Form keys
  final GlobalKey<FormState> loginFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> registerFormKey = GlobalKey<FormState>();

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    usernameController.dispose();
    super.onClose();
  }

  /// Toggle password visibility
  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  /// Toggle confirm password visibility
  void toggleConfirmPasswordVisibility() {
    obscureConfirmPassword.value = !obscureConfirmPassword.value;
  }

  /// Login user
  Future<void> login() async {
    if (!loginFormKey.currentState!.validate()) return;

    isLoading.value = true;
    errorMessage.value = '';

    try {
      await repository.login(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      Get.offAllNamed(AppRoutes.home);
    } catch (e) {
      final message = e.toString();
      errorMessage.value = message;
      _showError(message.contains('Exception:')
          ? message.split('Exception:').last.trim()
          : 'Something went wrong. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  /// Register new user
  Future<void> register() async {
    if (!registerFormKey.currentState!.validate()) return;

    if (passwordController.text != confirmPasswordController.text) {
      _showError('Passwords do not match');
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      await repository.register(
        email: emailController.text.trim(),
        password: passwordController.text,
        username: usernameController.text.trim(),
      );

      Get.offAllNamed(AppRoutes.home);
    } catch (e) {
      final message = e.toString();
      errorMessage.value = message;
      _showError(message.contains('Exception:')
          ? message.split('Exception:').last.trim()
          : 'Something went wrong. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  /// Navigate to register screen
  void goToRegister() {
    _clearFields();
    Get.toNamed(AppRoutes.register);
  }

  /// Navigate to login screen
  void goToLogin() {
    _clearFields();
    Get.back();
  }

  /// Skip authentication (demo mode)
  void skipAuth() {
    Get.offAllNamed(AppRoutes.home);
  }

  void _clearFields() {
    emailController.clear();
    passwordController.clear();
    confirmPasswordController.clear();
    usernameController.clear();
    errorMessage.value = '';
  }

  void _showError(String message) {
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.shade400,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
    );
  }

  // Validators
  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    if (!GetUtils.isEmail(value)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  String? validateUsername(String? value) {
    if (value == null || value.isEmpty) {
      return 'Username is required';
    }
    if (value.length < 3) {
      return 'Username must be at least 3 characters';
    }
    return null;
  }

  String? validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }
}
