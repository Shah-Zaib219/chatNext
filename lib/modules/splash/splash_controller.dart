import 'package:chat_nest/app/routes/app_routes.dart';
import 'package:chat_nest/data/services/auth_service.dart';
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
    final loggedIn = await AuthService.isLoggedIn();
    if (loggedIn) {
      Get.offAllNamed(AppRoutes.home);
    } else {
      Get.offAllNamed(AppRoutes.login);
    }
  }
}
