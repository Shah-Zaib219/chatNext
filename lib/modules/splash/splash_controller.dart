import 'package:chat_nest/app/routes/app_routes.dart';
import 'package:chat_nest/data/services/auth_service.dart';
import 'package:get/get.dart';

class SplashController extends GetxController {
  @override
  void onReady() {
    super.onReady();
    _goNext();
  }

  Future<void> _goNext() async {
    // Splash thori der dikhane ke liye
    await Future.delayed(const Duration(seconds: 2));

    // Logged in hai to Home, warna Login
    final loggedIn = await AuthService.instance.isLoggedIn();
    Get.offAllNamed(loggedIn ? AppRoutes.home : AppRoutes.login);
  }
}
