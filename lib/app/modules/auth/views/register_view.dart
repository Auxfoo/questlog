import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_theme.dart';
import '../controllers/auth_controller.dart';

/// Register screen view - Premium dual-mode design.
class RegisterView extends GetView<AuthController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkCanvas : AppTheme.lightCanvas,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color:
                isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
          ),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Form(
            key: controller.registerFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                _buildHeader(context),
                const SizedBox(height: 40),

                // Username field
                _buildUsernameField(context),
                const SizedBox(height: 16),

                // Email field
                _buildEmailField(context),
                const SizedBox(height: 16),

                // Password field
                _buildPasswordField(context),
                const SizedBox(height: 16),

                // Confirm password field
                _buildConfirmPasswordField(context),
                const SizedBox(height: 36),

                // Register button
                _buildRegisterButton(context),
                const SizedBox(height: 28),

                // Login link
                _buildLoginLink(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedDefaultTextStyle(
          duration: AppTheme.themeTransitionDuration,
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w700,
            color:
                isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
            letterSpacing: -1,
          ),
          child: const Text('Create Account'),
        ),
        const SizedBox(height: 8),
        AnimatedDefaultTextStyle(
          duration: AppTheme.themeTransitionDuration,
          style: TextStyle(
            fontSize: 16,
            color: isDark
                ? AppTheme.darkTextSecondary
                : AppTheme.lightTextSecondary,
          ),
          child: const Text('Start tracking your gaming journey'),
        ),
      ],
    );
  }

  InputDecoration _buildInputDecoration(
    BuildContext context, {
    required String label,
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(
        icon,
        color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: isDark ? AppTheme.darkCard : AppTheme.lightSurface,
      labelStyle: TextStyle(
        color:
            isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
      ),
      hintStyle: TextStyle(
        color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppTheme.zenAccent, width: 2),
      ),
    );
  }

  Widget _buildUsernameField(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return TextFormField(
      controller: controller.usernameController,
      textInputAction: TextInputAction.next,
      validator: controller.validateUsername,
      style: TextStyle(
        color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
      ),
      decoration: _buildInputDecoration(
        context,
        label: 'Username',
        hint: 'Choose a username',
        icon: Icons.person_outline_rounded,
      ),
    );
  }

  Widget _buildEmailField(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return TextFormField(
      controller: controller.emailController,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      validator: controller.validateEmail,
      style: TextStyle(
        color: isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
      ),
      decoration: _buildInputDecoration(
        context,
        label: 'Email',
        hint: 'Enter your email',
        icon: Icons.mail_outline_rounded,
      ),
    );
  }

  Widget _buildPasswordField(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Obx(() => TextFormField(
          controller: controller.passwordController,
          obscureText: controller.obscurePassword.value,
          textInputAction: TextInputAction.next,
          validator: controller.validatePassword,
          style: TextStyle(
            color:
                isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
          ),
          decoration: _buildInputDecoration(
            context,
            label: 'Password',
            hint: 'Create a password',
            icon: Icons.lock_outline_rounded,
            suffixIcon: IconButton(
              icon: Icon(
                controller.obscurePassword.value
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color:
                    isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
              ),
              onPressed: controller.togglePasswordVisibility,
            ),
          ),
        ));
  }

  Widget _buildConfirmPasswordField(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Obx(() => TextFormField(
          controller: controller.confirmPasswordController,
          obscureText: controller.obscureConfirmPassword.value,
          textInputAction: TextInputAction.done,
          validator: controller.validateConfirmPassword,
          onFieldSubmitted: (_) => controller.register(),
          style: TextStyle(
            color:
                isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
          ),
          decoration: _buildInputDecoration(
            context,
            label: 'Confirm Password',
            hint: 'Confirm your password',
            icon: Icons.lock_outline_rounded,
            suffixIcon: IconButton(
              icon: Icon(
                controller.obscureConfirmPassword.value
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color:
                    isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
              ),
              onPressed: controller.toggleConfirmPasswordVisibility,
            ),
          ),
        ));
  }

  Widget _buildRegisterButton(BuildContext context) {
    return Obx(() => SizedBox(
          height: 56,
          child: ElevatedButton(
            onPressed: controller.isLoading.value ? null : controller.register,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.zenAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: 0,
            ),
            child: controller.isLoading.value
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text(
                    'Create Account',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.3,
                    ),
                  ),
          ),
        ));
  }

  Widget _buildLoginLink(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AnimatedDefaultTextStyle(
          duration: AppTheme.themeTransitionDuration,
          style: TextStyle(
            color: isDark
                ? AppTheme.darkTextSecondary
                : AppTheme.lightTextSecondary,
          ),
          child: const Text('Already have an account? '),
        ),
        GestureDetector(
          onTap: controller.goToLogin,
          child: const Text(
            'Sign In',
            style: TextStyle(
              color: AppTheme.zenAccent,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
