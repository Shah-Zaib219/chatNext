import 'package:chat_nest/app/routes/app_pages.dart';
import 'package:chat_nest/app/routes/app_routes.dart';
import 'package:chat_nest/app/theme/app_theme.dart';
import 'package:chat_nest/data/services/firebase_emulator.dart';
import 'package:chat_nest/data/services/notification_service.dart';
import 'package:chat_nest/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

Future<void>  main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  if (useFirebaseEmulator) await connectToEmulator();
  await NotificationService.init();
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
      initialRoute: AppRoutes.splash,
      getPages: AppPages.pages,
    );
  }
  }

  