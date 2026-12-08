

import 'package:chat_nest/app/routes/app_routes.dart';
import 'package:chat_nest/modules/auth/login/login_view.dart';
import 'package:get/get_navigation/src/routes/get_route.dart';

class AppPages{
  static final pages=[
    GetPage(
      name: AppRoutes.login,
      page: ()=>LoginView(),
      
    )
  ];
}