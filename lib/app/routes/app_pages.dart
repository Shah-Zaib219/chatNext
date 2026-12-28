
import 'package:chat_nest/app/routes/app_routes.dart';
import 'package:chat_nest/modules/auth/login/login_controller.dart';
import 'package:chat_nest/modules/auth/login/login_view.dart';
import 'package:chat_nest/modules/auth/signup/signup_controller.dart';
import 'package:chat_nest/modules/auth/signup/signup_view.dart';
import 'package:chat_nest/modules/chat/chat_controller.dart';
import 'package:chat_nest/modules/chat_detail/chat_detail_controller.dart';
import 'package:chat_nest/modules/chat_detail/chat_detail_view.dart';
import 'package:chat_nest/modules/home/home_controller.dart';
import 'package:chat_nest/modules/home/home_view.dart';
import 'package:chat_nest/modules/notifications/notifications_controller.dart';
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
      page: () => const HomeView(),
      binding: BindingsBuilder(() {
        Get.put(ChatController());
        Get.put(NotificationsController());
        Get.put(HomeController());
      }),
    ),
    // Chat screen: arguments mein doosre user ka UserModel dein
    GetPage(
      name: AppRoutes.chat,
      page: () => const ChatDetailView(),
      binding: BindingsBuilder(() {
        Get.put(ChatDetailController());
      }),
    ),
  ];
}
