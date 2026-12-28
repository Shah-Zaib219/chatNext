import 'package:chat_nest/app/theme/app_color.dart';
import 'package:chat_nest/app/theme/app_text_styles.dart';
import 'package:chat_nest/app/utils/helpers.dart';
import 'package:chat_nest/modules/chat/chat_controller.dart';
import 'package:chat_nest/widgets/custom_widgets/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Pick a user to start a new chat
class NewChatView extends GetView<ChatController> {
  const NewChatView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New chat')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              onChanged: (text) => controller.search.value = text,
              decoration: const InputDecoration(
                hintText: 'Search by name or email',
                prefixIcon: Icon(Icons.search, color: AppColors.textSecondary),
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoadingUsers.value) {
                return const Center(child: CircularProgressIndicator());
              }
              final users = controller.filteredUsers;
              if (users.isEmpty) {
                return const Center(
                  child: Text('No users found', style: AppTextStyles.caption),
                );
              }
              return ListView.builder(
                itemCount: users.length,
                itemBuilder: (context, i) {
                  final user = users[i];
                  final online = user.isOnline;
                  return ListTile(
                    leading: UserAvatar(
                      initial: user.initial,
                      isOnline: online,
                    ),
                    title: Text(
                      user.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.title.copyWith(fontSize: 16),
                    ),
                    subtitle: Text(
                      online ? 'online' : formatLastSeen(user.lastSeen),
                      style: AppTextStyles.caption.copyWith(
                        color: online
                            ? AppColors.online
                            : AppColors.textSecondary,
                      ),
                    ),
                    onTap: () => controller.startChat(user),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}
