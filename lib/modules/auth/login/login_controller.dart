import 'package:chat_nest/app/routes/app_routes.dart';
import 'package:chat_nest/app/utils/error_messages.dart';
import 'package:chat_nest/app/utils/validators.dart';
import 'package:chat_nest/data/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoginController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();

  final isLoading = false.obs; // button par loader
  final hidePassword = true.obs; // password chhupa hua

  void togglePassword() {
    hidePassword.value = !hidePassword.value;
  }

  String? validateEmail(String? value) => Validators.email(value);

  String? validatePassword(String? value) => Validators.password(value);

  Future<void> login() async {
    if (!formKey.currentState!.validate()) return;

    isLoading.value = true;
    try {
      await AuthService.login(
        email: emailCtrl.text.trim(),
        password: passwordCtrl.text,
      );
      Get.offAllNamed(AppRoutes.home); // back dabane par login wapas na aaye
    } catch (e) {
      Get.snackbar('Login failed', friendlyError(e));
    }
    isLoading.value = false;
  }

  Future<void> forgotPassword() async {
    final email = emailCtrl.text.trim();
    if (Validators.email(email) != null) {
      Get.snackbar('Email', 'Enter your email address first');
      return;
    }
    try {
      await AuthService.resetPassword(email);
      Get.snackbar('Email sent', 'Check your inbox for the password reset link');
    } catch (e) {
      Get.snackbar('Error', friendlyError(e));
    }
  }

  void goToSignup() {
    Get.toNamed(AppRoutes.signup);
  }

  @override
  void onClose() {
    emailCtrl.dispose();
    passwordCtrl.dispose();
    super.onClose();
  }
}
