
import 'package:chat_nest/app/routes/app_routes.dart';
import 'package:chat_nest/modules/auth/login/login_controller.dart';
import 'package:chat_nest/modules/auth/login/login_view.dart';
import 'package:chat_nest/modules/auth/signup/signup_controller.dart';
import 'package:chat_nest/modules/auth/signup/signup_view.dart';
import 'package:chat_nest/modules/home/home_controller.dart';
import 'package:chat_nest/modules/home/home_view.dart';
import 'package:chat_nest/modules/splash/splash_controller.dart';
import 'package:chat_nest/modules/splash/splash_view.dart';
import 'package:get/get.dart';

class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      // Get.put: controller foran banta hai aur onReady chal jata hai
      binding: BindingsBuilder(() {
        Get.put(SplashController());
      }),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: BindingsBuilder(() => Get.lazyPut(() => LoginController())),
    ),
    GetPage(
      name: AppRoutes.signup,
      page: () => const SignupView(),
      binding: BindingsBuilder(() => Get.lazyPut(() => SignupController())),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () =>  HomeView(),
      binding: BindingsBuilder(()=>Get.lazyPut(()=>HomeController()))
    ),
  ];
}
