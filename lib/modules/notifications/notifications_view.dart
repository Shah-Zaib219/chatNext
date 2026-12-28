import 'package:chat_nest/app/theme/app_color.dart';
import 'package:chat_nest/app/theme/app_text_styles.dart';
import 'package:chat_nest/app/utils/helpers.dart';
import 'package:chat_nest/modules/notifications/notifications_controller.dart';
import 'package:chat_nest/widgets/custom_widgets/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// My latest notifications (live, from NotificationsController)
class NotificationsView extends GetView<NotificationsController> {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        final list = controller.visibleNotifications;
        if (list.isEmpty) {
          return Center(
            child: Text(
              controller.hasError.value
                  ? 'Could not load notifications'
                  : 'No notifications yet',
              style: AppTextStyles.caption,
            ),
          );
        }
        return ListView.separated(
          itemCount: list.length,
          separatorBuilder: (_, _) => const Divider(height: 0, indent: 80),
          itemBuilder: (context, i) {
            final item = list[i];
            final sender = controller.findSender(item.senderId)!;
            return ListTile(
              leading: UserAvatar(
                initial: sender.initial,
                isOnline: sender.isOnline,
              ),
              title: Text(
                'New message from ${sender.name}',
                style: AppTextStyles.body.copyWith(
                  fontWeight: item.read ? FontWeight.w400 : FontWeight.w600,
                ),
              ),
              subtitle: Text(
                item.text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption,
              ),
              trailing: Text(
                formatChatTime(item.time),
                style: AppTextStyles.caption.copyWith(
                  color: item.read
                      ? AppColors.textSecondary
                      : AppColors.primary,
                ),
              ),
              onTap: () => controller.openNotification(item, sender),
            );
          },
        );
      }),
    );
  }
}
