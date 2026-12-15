import 'package:chat_nest/app/routes/app_routes.dart';
import 'package:chat_nest/data/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoginController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();

  final isLoading = false.obs;
  final hidePassword = true.obs;

  final _authService = AuthService.instance;


  

  void togglePassword() => hidePassword.value = !hidePassword.value;

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    if (!GetUtils.isEmail(value.trim())) return 'Enter a valid email';
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Minimum 6 characters';
    return null;
  }

  Future<void> login() async {
    if (!formKey.currentState!.validate()) return;
    isLoading.value = true;
    try {
      await _authService.login(
        email: emailCtrl.text.trim(),
        password: passwordCtrl.text,
      );
      Get.offAllNamed(AppRoutes.home); // back dabane par login wapas na aaye
    } catch (e) {
      Get.snackbar('Login failed', _authService.errorMessage(e));
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> forgotPassword() async {
    final email = emailCtrl.text.trim();
    if (!GetUtils.isEmail(email)) {
      Get.snackbar('Email', 'Pehle apna email likhein');
      return;
    }
    try {
      await _authService.sendPasswordReset(email);
      Get.snackbar('Email sent', 'Password reset link email par bhej diya');
    } catch (e) {
      Get.snackbar('Error', _authService.errorMessage(e));
    }
  }

  void goToSignup() => Get.toNamed(AppRoutes.signup);

  @override
  void onClose() {
    emailCtrl.dispose();
    passwordCtrl.dispose();
    super.onClose();
  }
}
