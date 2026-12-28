import 'package:chat_nest/app/theme/app_color.dart';
import 'package:chat_nest/app/theme/app_text_styles.dart';
import 'package:chat_nest/app/utils/helpers.dart';
import 'package:chat_nest/app/utils/validators.dart';
import 'package:chat_nest/modules/chat_detail/chat_detail_controller.dart';
import 'package:chat_nest/widgets/custom_widgets/message_bubble.dart';
import 'package:chat_nest/widgets/custom_widgets/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Messages screen. Open it with a UserModel in Get.arguments.
class ChatDetailView extends GetView<ChatDetailController> {
  const ChatDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Obx(() {
          final user = controller.otherUser.value;
          return Row(
            children: [
              UserAvatar(
                initial: user.initial,
                isOnline: user.isOnline,
                radius: 18,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.title,
                    ),
                    Text(
                      controller.statusText,
                      style: AppTextStyles.caption.copyWith(
                        color: controller.otherTyping.value || user.isOnline
                            ? AppColors.online
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
      body: Column(
        children: [
          Expanded(child: _messages()),
          _input(),
        ],
      ),
    );
  }

  Widget _messages() {
    return Obx(() {
      if (controller.isLoding.value) {
        return const Center(child: CircularProgressIndicator());
      }
      final list = controller.messages;
      if (list.isEmpty) {
        return Center(
          child: Text(
            controller.hasError.value
                ? 'Could not load messages'
                : 'Say hi to ${controller.otherUser.value.name} 👋',
            style: AppTextStyles.caption,
          ),
        );
      }
      return ListView.builder(
        reverse: true, // newest message (index 0) at the bottom
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: list.length,
        itemBuilder: (context, i) {
          final msg = list[i];
          // date chip above the first message of each day
          final showDate =
              i == list.length - 1 || !isSameDay(msg.time, list[i + 1].time);
          return Column(
            children: [
              if (showDate) DateHeader(date: msg.time),
              MessageBubble(
                message: msg,
                isMe: msg.senderId == controller.myId,
                onLongPress: () => controller.confirmDelete(msg),
              ),
            ],
          );
        },
      );
    });
  }

  Widget _input() {
    return SafeArea(
      child: Container(
        color: AppColors.surface,
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: controller.msgCtrl,
                onChanged: controller.onTextChanged,
                minLines: 1,
                maxLines: 5,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(Validators.maxMessageLength),
                ],
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(hintText: 'Type a message'),
              ),
            ),
            const SizedBox(width: 8),
            Obx(
              () => CircleAvatar(
                radius: 24,
                backgroundColor: controller.hasText.value
                    ? AppColors.primary
                    : AppColors.border,
                child: IconButton(
                  tooltip: 'Send',
                  icon: const Icon(Icons.send_rounded, color: Colors.white),
                  onPressed: controller.hasText.value ? controller.send : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
