// ============================================================
// STATIC VERSION (dummy data, no controller) - active now
//
// When the controller, models and helpers are ready:
//   1. Delete the STATIC VERSION (from this line down to REAL VERSION).
//   2. Select all lines under REAL VERSION and press Ctrl + /
//      to uncomment them.
// ============================================================

import 'package:chat_nest/app/theme/app_text_styles.dart';
import 'package:chat_nest/modules/chat_detail/chat_detail_view.dart';
import 'package:chat_nest/widgets/custom_widgets/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Unread messages (static demo data)
class NotificationsView extends StatelessWidget {
  const NotificationsView({super.key});

  // static: dummy unread chats instead of NotificationsController.unreadChats
  static const List<Map<String, dynamic>> dummyUnread = [
    {'name': 'Ali Khan', 'count': 2, 'message': 'See you tomorrow!', 'time': '3:45 PM', 'online': true},
    {'name': 'Hamza Raza', 'count': 1, 'message': 'Did you push the code?', 'time': '11:02 AM', 'online': true},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: ListView.separated(
        itemCount: dummyUnread.length,
        separatorBuilder: (_, __) => const Divider(height: 0, indent: 80),
        itemBuilder: (context, i) {
          final item = dummyUnread[i];
          final String name = item['name'];
          final int count = item['count'];
          return ListTile(
            leading: UserAvatar(initial: name[0], isOnline: item['online']),
            title: Text(
              '$count new message${count > 1 ? 's' : ''} from $name',
              style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(item['message'],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption),
            trailing: Text(item['time'], style: AppTextStyles.caption),
            onTap: () => Get.to(() => ChatDetailView(name: name)),
          );
        },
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
// import 'package:chat_nest/modules/notifications/notifications_controller.dart';
// import 'package:chat_nest/widgets/custom_widgets/user_avatar.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
//
// /// Chats with unread messages for me (realtime)
// class NotificationsView extends GetView<NotificationsController> {
//   const NotificationsView({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Notifications')),
//       body: Obx(() {
//         final list = controller.unreadChats;
//         if (list.isEmpty) {
//           return const Center(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Icon(Icons.notifications_none, size: 72, color: AppColors.border),
//                 SizedBox(height: 12),
//                 Text("You're all caught up", style: AppTextStyles.title),
//                 SizedBox(height: 4),
//                 Text('New messages will show here', style: AppTextStyles.caption),
//               ],
//             ),
//           );
//         }
//         return ListView.separated(
//           itemCount: list.length,
//           separatorBuilder: (_, __) => const Divider(height: 0, indent: 80),
//           itemBuilder: (context, i) {
//             final chat = list[i];
//             final user = controller.userById(chat.otherUserId(controller.myId));
//             if (user == null) return const SizedBox.shrink();
//             final count = chat.unreadFor(controller.myId);
//             return ListTile(
//               leading: UserAvatar(initial: user.initial, isOnline: user.isOnline),
//               title: Text(
//                 '$count new message${count > 1 ? 's' : ''} from ${user.name}',
//                 style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
//               ),
//               subtitle: Text(chat.lastMessage,
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                   style: AppTextStyles.caption),
//               trailing: Text(formatChatListTime(chat.lastMessageTime),
//                   style: AppTextStyles.caption),
//               onTap: () => controller.open(user),
//             );
//           },
//         );
//       }),
//     );
//   }
// }
