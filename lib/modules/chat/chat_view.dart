import 'package:chat_nest/app/theme/app_color.dart';
import 'package:chat_nest/app/theme/app_text_styles.dart';
import 'package:chat_nest/modules/chat/chat_controller.dart';
import 'package:chat_nest/widgets/custom_widgets/chat_tile.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Chats tab
class ChatView extends GetView<ChatController> {
  const ChatView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chats')),
      body: Obx(() {
        if (controller.isLoading.value || controller.isLoadingUsers.value) {
          return const Center(child: CircularProgressIndicator());
        }
        final list = controller.visibleChats;
        if (list.isEmpty) {
          return Center(
            child: Text(
              controller.hasError.value
                  ? 'Could not load chats'
                  : 'No chats yet',
              style: AppTextStyles.caption,
            ),
          );
        }
        return ListView.separated(
          itemCount: list.length,
          separatorBuilder: (_, _) => const Divider(height: 0, indent: 80),
          itemBuilder: (context, i) {
            final chat = list[i];
            final user = controller.userById(chat.otherId)!;
            return ChatTile(
              chat: chat,
              user: user,
              myId: controller.myId,
              onTap: () => controller.openChat(user),
            );
          },
        );
      }),
      floatingActionButton: FloatingActionButton(
        tooltip: 'New chat',
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textOnPrimary,
        onPressed: controller.goToNewChat,
        child: const Icon(Icons.edit_outlined),
      ),
    );
  }
}
