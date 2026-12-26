import 'package:chat_nest/app/theme/app_color.dart';
import 'package:chat_nest/app/theme/app_text_styles.dart';
import 'package:chat_nest/app/utils/helpers.dart';
import 'package:chat_nest/modules/chat/chat_controller.dart';
import 'package:chat_nest/modules/chat_detail/chat_detail_view.dart';
import 'package:chat_nest/modules/notifications/notifications_controller.dart';
import 'package:chat_nest/widgets/custom_widgets/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// My latest notifications (live, from NotificationsController)
class NotificationsView extends StatelessWidget {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(NotificationsController());
    // same controller as the Chats tab, used to find the sender's name
    final chatController = Get.put(ChatController());

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        final users = chatController.users.toList();
        final list = controller.notifications.toList();
        if (list.isEmpty) {
          return const Center(
            child: Text('No notifications yet', style: AppTextStyles.caption),
          );
        }
        return ListView.separated(
          itemCount: list.length,
          separatorBuilder: (_, _) => const Divider(height: 0, indent: 80),
          itemBuilder: (context, i) {
            final item = list[i];
            final user = users.firstWhereOrNull((u) => u.uid == item.senderId);
            if (user == null) return const SizedBox.shrink();
            return ListTile(
              leading:
                  UserAvatar(initial: user.initial, isOnline: user.isOnline),
              title: Text(
                'New message from ${user.name}',
                style: AppTextStyles.body.copyWith(
                  fontWeight: item.read ? FontWeight.w400 : FontWeight.w600,
                ),
              ),
              subtitle: Text(item.text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption),
              trailing: Text(formatChatTime(item.time),
                  style: AppTextStyles.caption.copyWith(
                    color:
                        item.read ? AppColors.textSecondary : AppColors.primary,
                  )),
              onTap: () =>
                  Get.to(() => const ChatDetailView(), arguments: user),
            );
          },
        );
      }),
    );
  }
}

// ============================================================
// OLD REFERENCE VERSION (not used, the code above is live)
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
//           separatorBuilder: (_, _) => const Divider(height: 0, indent: 80),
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
