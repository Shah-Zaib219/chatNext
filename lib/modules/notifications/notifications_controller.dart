import 'dart:async';

import 'package:chat_nest/app/routes/app_routes.dart';
import 'package:chat_nest/data/models/notification_model.dart';
import 'package:chat_nest/data/models/user_model.dart';
import 'package:chat_nest/modules/chat/chat_controller.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

// Notifications tab aur bottom bar ka badge
class NotificationsController extends GetxController {
  String myId = '';
  final notifications = <NotificationModel>[].obs; // nayi pehle
  final isLoading = true.obs;
  final hasError = false.obs;

  StreamSubscription? notificationsListner;

  @override
  void onInit() {
    super.onInit();
    myId = FirebaseAuth.instance.currentUser!.uid;
    listenToNotifications();
  }

  void listenToNotifications() {
    // Aakhri 50 notifications
    notificationsListner = FirebaseDatabase.instance
        .ref('notifications/$myId')
        .limitToLast(50)
        .onValue
        .listen(
          (event) {
            final list = <NotificationModel>[];
            final data = event.snapshot.value;
            if (data is Map) {
              data.forEach((id, value) {
                if (value is! Map) return;
                final item = NotificationModel.fromMap(id, value);
                if (item.senderId.isNotEmpty) list.add(item);
              });
            }
            list.sort((a, b) => b.time.compareTo(a.time)); // nayi upar
            notifications.value = list;
            isLoading.value = false;
          },
          onError: (Object e) {
            debugPrint('Notifications error: $e');
            hasError.value = true;
            isLoading.value = false;
          },
        );
  }

  /// Jin ka bhejne wala mojood hai (list aur badge dono yahi use karte hain)
  List<NotificationModel> get visibleNotifications =>
      notifications.where((item) => findSender(item.senderId) != null).toList();

  /// Badge ki ginti
  int get unreadCount =>
      visibleNotifications.where((item) => !item.read).length;

  UserModel? findSender(String uid) => Get.find<ChatController>().userById(uid);

  /// Tap: read karo aur chat kholo
  void openNotification(NotificationModel item, UserModel sender) {
    if (!item.read) {
      FirebaseDatabase.instance
          .ref('notifications/$myId/${item.id}/read')
          .set(true)
          .catchError((Object e) => debugPrint('Mark read error: $e'));
    }
    Get.toNamed(AppRoutes.chat, arguments: sender);
  }

  @override
  void onClose() {
    notificationsListner?.cancel();
    super.onClose();
  }
}
