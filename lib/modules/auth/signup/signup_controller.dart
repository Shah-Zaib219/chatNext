import 'package:chat_nest/app/routes/app_routes.dart';
import 'package:chat_nest/app/utils/error_messages.dart';
import 'package:chat_nest/app/utils/validators.dart';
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

  void togglePassword() {
    hidePassword.value = !hidePassword.value;
  }

  String? validateName(String? value) => Validators.name(value);

  String? validateEmail(String? value) => Validators.email(value);

  String? validatePassword(String? value) => Validators.password(value);

  String? validateConfirm(String? value) =>
      Validators.confirmPassword(value, passwordCtrl.text);

  Future<void> signUp() async {
    if (!formKey.currentState!.validate()) return;

    isLoading.value = true;
    try {
      await AuthService.signUp(
        name: nameCtrl.text.trim(),
        email: emailCtrl.text.trim(),
        password: passwordCtrl.text,
      );
      Get.offAllNamed(AppRoutes.home);
    } catch (e) {
      Get.snackbar('Signup failed', friendlyError(e));
    }
    isLoading.value = false;
  }

  void goToLogin() {
    // Get.back() snackbar khula ho to sirf snackbar band karta hai
    Get.key.currentState?.pop();
  }

  @override
  void onClose() {
    nameCtrl.dispose();
    emailCtrl.dispose();
    passwordCtrl.dispose();
    confirmCtrl.dispose();
    super.onClose();
  }
}
