import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../widgets/app_text_field.dart';
import '../../../widgets/primary_button.dart';
import '../controllers/auth_controller.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});

  final AuthController controller = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.padding),
          child: Form(
            key: controller.loginFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SizedBox(height: 8),
                const Text(
                  'Welcome Back!',
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Obx(
                  () => Text(
                    'Role: ${controller.selectedRole.value?.label ?? 'Not selected'}',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: controller.emailController,
                  keyboardType: TextInputType.emailAddress,
                  label: 'Email ID',
                  prefixIcon: const Icon(Icons.email_outlined),
                  validator: controller.validateEmail,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  controller: controller.passwordController,
                  keyboardType: TextInputType.visiblePassword,
                  label: 'Password',
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  validator: controller.validatePassword,
                ),
                const SizedBox(height: 14),
                Obx(
                  () => PrimaryButton(
                    text: controller.isEmailLoading.value
                        ? 'Please wait...'
                        : 'Login with Email',
                    isLoading: controller.isEmailLoading.value,
                    onPressed: controller.isEmailLoading.value
                        ? null
                        : controller.continueWithEmail,
                  ),
                ),
                const SizedBox(height: 18),
                const Center(child: Text('or continue with')),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Obx(
                        () => OutlinedButton.icon(
                          onPressed: controller.isGoogleLoading.value
                              ? null
                              : controller.continueWithGoogle,
                          icon: const Icon(Icons.g_mobiledata),
                          label: Text(
                            controller.isGoogleLoading.value
                                ? 'Please wait...'
                                : 'Google',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
