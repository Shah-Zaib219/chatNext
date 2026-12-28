import 'package:chat_nest/app/routes/app_routes.dart';
import 'package:chat_nest/data/services/auth_service.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class SplashController extends GetxController {
  @override
  void onReady() {
    super.onReady();
    goNext();
  }

  Future<void> goNext() async {
    // Splash 2 second dikhao
    await Future.delayed(const Duration(seconds: 2));

    // Logged in hai to Home, warna Login
    var loggedIn = false;
    try {
      loggedIn = await AuthService.isLoggedIn();
    } catch (e) {
      debugPrint('Login check error: $e'); // splash par atke na rahein
    }
    if (loggedIn) {
      Get.offAllNamed(AppRoutes.home);
    } else {
      Get.offAllNamed(AppRoutes.login);
    }
  }
}
