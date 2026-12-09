import 'package:chat_nest/app/routes/app_routes.dart';
import 'package:chat_nest/app/theme/app_color.dart';
import 'package:chat_nest/app/theme/app_text_styles.dart';
import 'package:chat_nest/modules/auth/login/login_controller.dart';
import 'package:chat_nest/widgets/custom_widgets/custom_button.dart';
import 'package:chat_nest/widgets/custom_widgets/custom_input_field.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

// class LoginView extends GetView<LoginController> {
class LoginView extends StatelessWidget {
   LoginView({super.key});
  @override
  Widget build(BuildContext context) {
  final controller=Get.put(LoginController());

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: controller.LoginForm,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),

                const Icon(
                  Icons.chat_bubble_rounded,
                  size: 56,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 24),
                const Text('Welcome back', style: AppTextStyles.heading),
                const SizedBox(height: 8),
                const Text(
                  'Log in to continue chatting',
                  style: AppTextStyles.caption,
                ),
                const SizedBox(height: 32),
                CustomTextField(
                  controller: controller.emailctrl,
                  hint: 'Email address',
                  icon: Icons.mail_outline,
                  keyboard: TextInputType.emailAddress,
                  validator: controller.validateEmail,
                ),
                const SizedBox(height: 16),
                Obx(
                  () => CustomTextField(
                    controller: controller.passwordctrl,
                    hint: 'Password',
                    icon: Icons.lock_outline,
                    obscure: controller.hidepassword.value,
                    // validator: controller.validatePassword,
                    suffix: IconButton(
                      icon: Icon(
                        controller.hidepassword.value
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                      onPressed: controller.togglePassword,
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () =>
                        Get.snackbar('Reset', 'Password reset link sent'),
                    child: const Text('Forgot password?'),
                  ),
                ),
                const SizedBox(height: 8),
                Obx(
                  () => CustomButton(
                    label: 'Log In',
                    loading: controller.isloading.value,
                    onPressed: controller.login,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,

                  children: [
                    const Text(
                      "Don't have an account? ",
                      style: AppTextStyles.caption,
                    ),
                    GestureDetector(
                      onTap: () => Get.toNamed(AppRoutes.login),
                      child: const Text(
                        'Sign up',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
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
