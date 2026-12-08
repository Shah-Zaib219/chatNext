import 'package:chat_nest/app/routes/app_pages.dart';
import 'package:chat_nest/app/routes/app_routes.dart';
import 'package:chat_nest/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

void main() {
  runApp(const ChatNest());
}
  class ChatNest extends StatelessWidget {
  const ChatNest({super.key});
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ChatNest',
     theme: AppTheme.light,
      initialRoute:  AppRoutes.login,
      getPages: AppPages.pages,
    );
  }
  }

 