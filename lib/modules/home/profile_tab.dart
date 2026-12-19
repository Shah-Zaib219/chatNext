// ============================================================
// STATIC VERSION (dummy data, no controller) - active now
//
// When the controller, models and helpers are ready:
//   1. Delete the STATIC VERSION (from this line down to REAL VERSION).
//   2. Select all lines under REAL VERSION and press Ctrl + /
//      to uncomment them.
// ============================================================

import 'package:chat_nest/app/theme/app_color.dart';
import 'package:chat_nest/app/theme/app_text_styles.dart';
import 'package:chat_nest/app/routes/app_routes.dart';
import 'package:chat_nest/data/services/auth_service.dart';
import 'package:chat_nest/modules/home/home_controller.dart';
import 'package:chat_nest/widgets/custom_widgets/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  // static: dummy profile instead of HomeController.profile
 

  @override
  Widget build(BuildContext context) {

    final controller = Get.find<HomeController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      // Obx rebuilds this part whenever controller.profile changes
      body: Obx(() {
        final user = controller.profile.value;
        // Profile is loaded async, so it is null for a moment at startup
        if (user == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: UserAvatar(initial: user.initial, radius: 44, isOnline: true),
          ),
          const SizedBox(height: 16),
           Center(child: Text(user.name, style: AppTextStyles.heading)),
          const SizedBox(height: 4),
           Center(child: Text(user.email, style: AppTextStyles.caption)),
          const SizedBox(height: 32),
          Card(
            elevation: 0,
            color: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: AppColors.border),
            ),
            child: Column(
              children: [
                 ListTile(
                  leading: Icon(Icons.badge_outlined),
                  title: Text('User ID'),
                  subtitle: Text(user.uid, style: AppTextStyles.caption),
                ),
                const Divider(height: 0),
                ListTile(
                  leading: const Icon(Icons.logout, color: AppColors.error),
                  title: const Text('Log out',
                      style: TextStyle(color: AppColors.error)),
                  // Firebase se logout, phir Login screen
                  onTap: () async {
                    controller.confirmLogout();
                  },
                ),
              ],
            ),
          ),
        ],
      );
      }),
    );
  }
}

// ============================================================
// REAL VERSION (uses the controller) - uncomment when ready
// ============================================================
// import 'package:chat_nest/app/theme/app_color.dart';
// import 'package:chat_nest/app/theme/app_text_styles.dart';
// import 'package:chat_nest/modules/home/home_controller.dart';
// import 'package:chat_nest/widgets/custom_widgets/user_avatar.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
//
// class ProfileTab extends GetView<HomeController> {
//   const ProfileTab({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Profile')),
//       body: Obx(() {
//         final user = controller.profile.value;
//         if (user == null) {
//           return const Center(child: CircularProgressIndicator());
//         }
//         return ListView(
//           padding: const EdgeInsets.all(24),
//           children: [
//             Center(
//               child: UserAvatar(initial: user.initial, radius: 44, isOnline: true),
//             ),
//             const SizedBox(height: 16),
//             Center(child: Text(user.name, style: AppTextStyles.heading)),
//             const SizedBox(height: 4),
//             Center(child: Text(user.email, style: AppTextStyles.caption)),
//             const SizedBox(height: 32),
//             Card(
//               elevation: 0,
//               color: AppColors.surface,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 side: const BorderSide(color: AppColors.border),
//               ),
//               child: Column(
//                 children: [
//                   ListTile(
//                     leading: const Icon(Icons.badge_outlined),
//                     title: const Text('User ID'),
//                     subtitle: Text(user.uid, style: AppTextStyles.caption),
//                   ),
//                   const Divider(height: 0),
//                   ListTile(
//                     leading: const Icon(Icons.logout, color: AppColors.error),
//                     title: const Text('Log out',
//                         style: TextStyle(color: AppColors.error)),
//                     onTap: controller.confirmLogout,
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         );
//       }),
//     );
//   }
// }
