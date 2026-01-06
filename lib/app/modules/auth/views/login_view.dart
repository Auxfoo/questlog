import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_theme.dart';
import '../controllers/auth_controller.dart';

/// Login screen view - Premium dual-mode design.
class LoginView extends GetView<AuthController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkCanvas : AppTheme.lightCanvas,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Form(
            key: controller.loginFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 48),

                // Header
                _buildHeader(context),
                const SizedBox(height: 56),

                // Email field
                _buildEmailField(context),
                const SizedBox(height: 16),

                // Password field
                _buildPasswordField(context),
                const SizedBox(height: 32),

                // Login button
                _buildLoginButton(context),
                const SizedBox(height: 20),

                // Divider
                _buildDivider(context),
                const SizedBox(height: 20),

                // Skip button
                _buildSkipButton(context),
                const SizedBox(height: 40),

                // Register link
                _buildRegisterLink(context),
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
        // App icon
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: AppTheme.zenAccent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.gamepad_rounded,
            size: 28,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 28),

        AnimatedDefaultTextStyle(
          duration: AppTheme.themeTransitionDuration,
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w700,
            color:
                isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
            letterSpacing: -1,
          ),
          child: const Text('Welcome back'),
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
          child: const Text('Sign in to continue your journey'),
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
          textInputAction: TextInputAction.done,
          validator: controller.validatePassword,
          onFieldSubmitted: (_) => controller.login(),
          style: TextStyle(
            color:
                isDark ? AppTheme.darkTextPrimary : AppTheme.lightTextPrimary,
          ),
          decoration: _buildInputDecoration(
            context,
            label: 'Password',
            hint: 'Enter your password',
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

  Widget _buildLoginButton(BuildContext context) {
    return Obx(() => SizedBox(
          height: 56,
          child: ElevatedButton(
            onPressed: controller.isLoading.value ? null : controller.login,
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
                    'Sign In',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.3,
                    ),
                  ),
          ),
        ));
  }

  Widget _buildDivider(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Expanded(
          child: Divider(
            color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AnimatedDefaultTextStyle(
            duration: AppTheme.themeTransitionDuration,
            style: TextStyle(
              color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
            ),
            child: const Text('or'),
          ),
        ),
        Expanded(
          child: Divider(
            color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
          ),
        ),
      ],
    );
  }

  Widget _buildSkipButton(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return OutlinedButton.icon(
      onPressed: controller.skipAuth,
      icon: const Icon(Icons.explore_outlined, size: 20),
      label: const Text('Explore Without Account'),
      style: OutlinedButton.styleFrom(
        foregroundColor:
            isDark ? AppTheme.darkTextSecondary : AppTheme.lightTextSecondary,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        side: BorderSide(
          color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
        ),
      ),
    );
  }

  Widget _buildRegisterLink(BuildContext context) {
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
          child: const Text("Don't have an account? "),
        ),
        GestureDetector(
          onTap: controller.goToRegister,
          child: const Text(
            'Sign Up',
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
