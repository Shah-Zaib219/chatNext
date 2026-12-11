// ============================================================
// STATIC VERSION (dummy data, no controller) - active now
//
// When the controller, models and helpers are ready:
//   1. Delete the STATIC VERSION (from this line down to REAL VERSION).
//   2. Select all lines under REAL VERSION and press Ctrl + /
//      to uncomment them.
// ============================================================

import 'package:chat_nest/app/theme/app_color.dart';
import 'package:chat_nest/app/theme/app_text_styles.dart';
import 'package:chat_nest/modules/auth/signup/signup_view.dart';
import 'package:chat_nest/modules/home/home_view.dart';
import 'package:chat_nest/widgets/custom_widgets/custom_button.dart';
import 'package:chat_nest/widgets/custom_widgets/custom_input_field.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoginView extends StatelessWidget {
  LoginView({super.key});

  // static: local fields instead of LoginController
  final formKey = GlobalKey<FormState>();
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                const Icon(Icons.chat_bubble_rounded,
                    size: 56, color: AppColors.primary),
                const SizedBox(height: 24),
                const Text('Welcome back', style: AppTextStyles.heading),
                const SizedBox(height: 8),
                const Text('Log in to continue chatting',
                    style: AppTextStyles.caption),
                const SizedBox(height: 32),
                CustomTextField(
                  controller: emailCtrl,
                  hint: 'Email address',
                  icon: Icons.mail_outline,
                  keyboard: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: passwordCtrl,
                  hint: 'Password',
                  icon: Icons.lock_outline,
                  obscure: true,
                  suffix: IconButton(
                    icon: const Icon(Icons.visibility_off_outlined),
                    onPressed: () {},
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {},
                    child: const Text('Forgot password?'),
                  ),
                ),
                const SizedBox(height: 8),
                CustomButton(
                  label: 'Log In',
                  // static: open Home directly (no Firebase yet)
                  onPressed: () => Get.offAll(() => const HomeView()),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Don't have an account? ",
                        style: AppTextStyles.caption),
                    GestureDetector(
                      onTap: () => Get.to(() => SignupView()),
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

// ============================================================
// REAL VERSION (uses the controller) - uncomment when ready
// ============================================================
// import 'package:chat_nest/app/theme/app_color.dart';
// import 'package:chat_nest/app/theme/app_text_styles.dart';
// import 'package:chat_nest/modules/auth/login/login_controller.dart';
// import 'package:chat_nest/widgets/custom_widgets/custom_button.dart';
// import 'package:chat_nest/widgets/custom_widgets/custom_input_field.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
//
// class LoginView extends GetView<LoginController> {
//   const LoginView({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.all(24),
//           child: Form(
//             key: controller.formKey,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const SizedBox(height: 40),
//                 const Icon(Icons.chat_bubble_rounded,
//                     size: 56, color: AppColors.primary),
//                 const SizedBox(height: 24),
//                 const Text('Welcome back', style: AppTextStyles.heading),
//                 const SizedBox(height: 8),
//                 const Text('Log in to continue chatting',
//                     style: AppTextStyles.caption),
//                 const SizedBox(height: 32),
//                 CustomTextField(
//                   controller: controller.emailCtrl,
//                   hint: 'Email address',
//                   icon: Icons.mail_outline,
//                   keyboard: TextInputType.emailAddress,
//                   validator: controller.validateEmail,
//                 ),
//                 const SizedBox(height: 16),
//                 Obx(
//                   () => CustomTextField(
//                     controller: controller.passwordCtrl,
//                     hint: 'Password',
//                     icon: Icons.lock_outline,
//                     obscure: controller.hidePassword.value,
//                     validator: controller.validatePassword,
//                     suffix: IconButton(
//                       icon: Icon(controller.hidePassword.value
//                           ? Icons.visibility_off_outlined
//                           : Icons.visibility_outlined),
//                       onPressed: controller.togglePassword,
//                     ),
//                   ),
//                 ),
//                 Align(
//                   alignment: Alignment.centerRight,
//                   child: TextButton(
//                     onPressed: controller.forgotPassword,
//                     child: const Text('Forgot password?'),
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 Obx(
//                   () => CustomButton(
//                     label: 'Log In',
//                     loading: controller.isLoading.value,
//                     onPressed: controller.login,
//                   ),
//                 ),
//                 const SizedBox(height: 24),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     const Text("Don't have an account? ",
//                         style: AppTextStyles.caption),
//                     GestureDetector(
//                       onTap: controller.goToSignup,
//                       child: const Text(
//                         'Sign up',
//                         style: TextStyle(
//                           color: AppColors.primary,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
