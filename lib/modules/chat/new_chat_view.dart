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
import 'package:chat_nest/modules/chat_detail/chat_detail_view.dart';
import 'package:chat_nest/widgets/custom_widgets/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Pick a user to start a new chat (static demo data)
class NewChatView extends StatelessWidget {
  const NewChatView({super.key});

  // static: dummy users instead of ChatController.filteredUsers
  static const List<Map<String, dynamic>> dummyUsers = [
    {'name': 'Ali Khan', 'status': 'online', 'online': true},
    {'name': 'Ayesha Malik', 'status': 'last seen today at 1:15 PM', 'online': false},
    {'name': 'Hamza Raza', 'status': 'online', 'online': true},
    {'name': 'Sara Ahmed', 'status': 'last seen yesterday at 9:30 PM', 'online': false},
    {'name': 'Usman Tariq', 'status': 'last seen 25 min ago', 'online': false},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New chat')),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search by name or email',
                prefixIcon: Icon(Icons.search, color: AppColors.textSecondary),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: dummyUsers.length,
              itemBuilder: (context, i) {
                final user = dummyUsers[i];
                final String name = user['name'];
                final bool online = user['online'];
                return ListTile(
                  leading: UserAvatar(initial: name[0], isOnline: online),
                  title: Text(name,
                      style: AppTextStyles.title.copyWith(fontSize: 16)),
                  subtitle: Text(
                    user['status'],
                    style: AppTextStyles.caption.copyWith(
                      color: online ? AppColors.online : AppColors.textSecondary,
                    ),
                  ),
                  onTap: () => Get.off(() => ChatDetailView(name: name)),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// REAL VERSION (uses the controller) - uncomment when ready
// ============================================================
// import 'package:chat_nest/app/theme/app_color.dart';
// import 'package:chat_nest/app/theme/app_text_styles.dart';
// import 'package:chat_nest/app/utils/helpers.dart';
// import 'package:chat_nest/modules/chat/chat_controller.dart';
// import 'package:chat_nest/widgets/custom_widgets/user_avatar.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
//
// /// Pick a user to start a new chat
// class NewChatView extends GetView<ChatController> {
//   const NewChatView({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('New chat')),
//       body: Column(
//         children: [
//           Padding(
//             padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
//             child: TextField(
//               onChanged: (v) => controller.search.value = v,
//               decoration: const InputDecoration(
//                 hintText: 'Search by name or email',
//                 prefixIcon: Icon(Icons.search, color: AppColors.textSecondary),
//               ),
//             ),
//           ),
//           Expanded(
//             child: Obx(() {
//               if (controller.isLoadingUsers.value) {
//                 return const Center(child: CircularProgressIndicator());
//               }
//               final users = controller.filteredUsers;
//               if (users.isEmpty) {
//                 return const Center(
//                   child: Text(
//                     'No users found.\nSign up a second account to test.',
//                     textAlign: TextAlign.center,
//                     style: AppTextStyles.caption,
//                   ),
//                 );
//               }
//               return ListView.builder(
//                 itemCount: users.length,
//                 itemBuilder: (context, i) {
//                   final user = users[i];
//                   return ListTile(
//                     leading:
//                         UserAvatar(initial: user.initial, isOnline: user.isOnline),
//                     title: Text(user.name,
//                         style: AppTextStyles.title.copyWith(fontSize: 16)),
//                     subtitle: Text(
//                       user.isOnline ? 'online' : formatLastSeen(user.lastSeen),
//                       style: AppTextStyles.caption.copyWith(
//                         color: user.isOnline
//                             ? AppColors.online
//                             : AppColors.textSecondary,
//                       ),
//                     ),
//                     onTap: () => controller.startChat(user),
//                   );
//                 },
//               );
//             }),
//           ),
//         ],
//       ),
//     );
//   }
// }
