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
import 'package:chat_nest/app/utils/helpers.dart';
import 'package:chat_nest/modules/chat/chat_controller.dart';
import 'package:chat_nest/modules/chat_detail/chat_detail_view.dart';
import 'package:chat_nest/widgets/custom_widgets/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Chats tab
class ChatView extends StatelessWidget {
  const ChatView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ChatController());

    return Scaffold(
      appBar: AppBar(title: const Text('Chats')),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.chats.isEmpty) {
          return const Center(
            child: Text('No chats yet', style: AppTextStyles.caption),
          );
        }
        return ListView.separated(
          itemCount: controller.chats.length,
          separatorBuilder: (_, _) => const Divider(height: 0, indent: 80),
          itemBuilder: (context, i) {
            final chat = controller.chats[i];

            // chat ke doosre user ko users list mein se dhoondo
            final user = controller.users
                .firstWhereOrNull((u) => u.uid == chat.otherId);
            if (user == null) return const SizedBox.shrink();

            final int unread = chat.unread[controller.myId] ?? 0;
            final bool isTyping = chat.typing[chat.otherId] ?? false;
            final String message = isTyping
                ? 'typing...'
                : chat.lastSenderId == controller.myId
                    ? 'You: ${chat.lastMessage}'
                    : chat.lastMessage;

            return ListTile(
              onTap: () => Get.to(() => ChatDetailView(name: user.name)),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              leading: UserAvatar(initial: user.initial, isOnline: user.isOnline),
              title: Text(user.name,
                  style: AppTextStyles.title.copyWith(fontSize: 16)),
              subtitle: Text(
                message,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color:
                      isTyping ? AppColors.secondary : AppColors.textSecondary,
                  fontWeight: unread > 0 ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatChatTime(chat.time),
                    style: AppTextStyles.caption.copyWith(
                      color: unread > 0
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (unread > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text('$unread',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 12)),
                    ),
                ],
              ),
            );
          },
        );
      }),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textOnPrimary,
        onPressed: controller.goToNewChat,
        child: const Icon(Icons.edit_outlined),
      ),
    );
  }
}

// ============================================================
// REAL VERSION (uses the controller) - uncomment when ready
// ============================================================
// import 'package:chat_nest/app/theme/app_color.dart';
// import 'package:chat_nest/app/theme/app_text_styles.dart';
// import 'package:chat_nest/modules/chat/chat_controller.dart';
// import 'package:chat_nest/widgets/custom_widgets/chat_tile.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
//
// /// Chats tab
// class ChatView extends GetView<ChatController> {
//   const ChatView({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Chats')),
//       body: Obx(() {
//         if (controller.isLoadingChats.value) {
//           return const Center(child: CircularProgressIndicator());
//         }
//         final list = controller.visibleChats;
//         if (list.isEmpty) {
//           return const Center(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Icon(Icons.forum_outlined, size: 72, color: AppColors.border),
//                 SizedBox(height: 12),
//                 Text('No chats yet', style: AppTextStyles.title),
//                 SizedBox(height: 4),
//                 Text('Tap the button below to start a chat',
//                     style: AppTextStyles.caption),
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
//             return ChatTile(
//               chat: chat,
//               user: user,
//               myId: controller.myId,
//               onTap: () => controller.openChat(user),
//             );
//           },
//         );
//       }),
//       floatingActionButton: FloatingActionButton(
//         backgroundColor: AppColors.primary,
//         foregroundColor: AppColors.textOnPrimary,
//         onPressed: controller.goToNewChat,
//         child: const Icon(Icons.edit_outlined),
//       ),
//     );
//   }
// }
