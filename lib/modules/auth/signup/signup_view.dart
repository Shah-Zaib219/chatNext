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
import 'package:chat_nest/modules/home/home_view.dart';
import 'package:chat_nest/widgets/custom_widgets/custom_button.dart';
import 'package:chat_nest/widgets/custom_widgets/custom_input_field.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SignupView extends StatelessWidget {
  SignupView({super.key});

  // static: local fields instead of SignupController
  final formKey = GlobalKey<FormState>();
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final confirmCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Create account', style: AppTextStyles.heading),
                const SizedBox(height: 8),
                const Text('Sign up to start chatting',
                    style: AppTextStyles.caption),
                const SizedBox(height: 32),
                CustomTextField(
                  controller: nameCtrl,
                  hint: 'Full name',
                  icon: Icons.person_outline,
                ),
                const SizedBox(height: 16),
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
                const SizedBox(height: 16),
                CustomTextField(
                  controller: confirmCtrl,
                  hint: 'Confirm password',
                  icon: Icons.lock_outline,
                  obscure: true,
                ),
                const SizedBox(height: 28),
                CustomButton(
                  label: 'Sign Up',
                  // static: open Home directly (no Firebase yet)
                  onPressed: () => Get.offAll(() => const HomeView()),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Already have an account? ',
                        style: AppTextStyles.caption),
                    GestureDetector(
                      onTap: () => Get.back(),
                      child: const Text(
                        'Log in',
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
// import 'package:chat_nest/modules/auth/signup/signup_controller.dart';
// import 'package:chat_nest/widgets/custom_widgets/custom_button.dart';
// import 'package:chat_nest/widgets/custom_widgets/custom_input_field.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
//
// class SignupView extends GetView<SignupController> {
//   const SignupView({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
//           child: Form(
//             key: controller.formKey,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text('Create account', style: AppTextStyles.heading),
//                 const SizedBox(height: 8),
//                 const Text('Sign up to start chatting',
//                     style: AppTextStyles.caption),
//                 const SizedBox(height: 32),
//                 CustomTextField(
//                   controller: controller.nameCtrl,
//                   hint: 'Full name',
//                   icon: Icons.person_outline,
//                   validator: controller.validateName,
//                 ),
//                 const SizedBox(height: 16),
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
//                 const SizedBox(height: 16),
//                 Obx(
//                   () => CustomTextField(
//                     controller: controller.confirmCtrl,
//                     hint: 'Confirm password',
//                     icon: Icons.lock_outline,
//                     obscure: controller.hidePassword.value,
//                     validator: controller.validateConfirm,
//                   ),
//                 ),
//                 const SizedBox(height: 28),
//                 Obx(
//                   () => CustomButton(
//                     label: 'Sign Up',
//                     loading: controller.isLoading.value,
//                     onPressed: controller.signUp,
//                   ),
//                 ),
//                 const SizedBox(height: 24),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     const Text('Already have an account? ',
//                         style: AppTextStyles.caption),
//                     GestureDetector(
//                       onTap: controller.goToLogin,
//                       child: const Text(
//                         'Log in',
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
