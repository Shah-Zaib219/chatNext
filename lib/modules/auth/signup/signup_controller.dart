import 'package:chat_nest/app/routes/app_routes.dart';
import 'package:chat_nest/data/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SignupController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final confirmCtrl = TextEditingController();

  final isLoading = false.obs;
  final hidePassword = true.obs;

  final _authService = AuthService.instance;

  void togglePassword() => hidePassword.value = !hidePassword.value;

  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Name is required';
    if (value.trim().length < 3) return 'Minimum 3 characters';
    return null;
  }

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

  String? validateConfirm(String? value) {
    if (value != passwordCtrl.text) return 'Passwords do not match';
    return null;
  }

  Future<void> signUp() async {
    if (!formKey.currentState!.validate()) return;
    isLoading.value = true;
    try {
      // Auth + Firestore ka kaam AuthService karta hai
      await _authService.signUp(
        name: nameCtrl.text.trim(),
        email: emailCtrl.text.trim(),
        password: passwordCtrl.text,
      );
      Get.offAllNamed(AppRoutes.home);
    } catch (e) {
      Get.snackbar('Signup failed', _authService.errorMessage(e));
    } finally {
      isLoading.value = false;
    }
  }

  void goToLogin() => Get.back();

  @override
  void onClose() {
    nameCtrl.dispose();
    emailCtrl.dispose();
    passwordCtrl.dispose();
    confirmCtrl.dispose();
    super.onClose();
  }
}
