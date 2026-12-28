import 'dart:async';

import 'package:chat_nest/app/routes/app_routes.dart';
import 'package:chat_nest/data/models/chat_model.dart';
import 'package:chat_nest/data/models/user_model.dart';
import 'package:chat_nest/modules/chat/new_chat_view.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class ChatController extends GetxController {
  String myId = '';
  final chats = <ChatModel>[].obs;
  final users = <UserModel>[].obs;

  final search = ''.obs;
  final isLoading = true.obs;
  final isLoadingUsers = true.obs;
  final hasError = false.obs; // chats ya users load na ho sake

  StreamSubscription? chatsListner;
  StreamSubscription? userListner;

  @override
  void onInit() {
    super.onInit();
    myId = FirebaseAuth.instance.currentUser!.uid;
    listenToChats();
    listentoUsers();
  }

  /// chat list dekhni ha
  void listenToChats() {
    chatsListner = FirebaseDatabase.instance
        .ref('userChats/$myId')
        .onValue
        .listen((event) {
          final list = <ChatModel>[];
          final data = event.snapshot.value;
          if (data is Map) {
            data.forEach((chatId, value) {
              if (value is! Map) return;
              final chat = ChatModel.fromMap(chatId, value);
              if (chat.otherId.isNotEmpty) list.add(chat);
            });
          }

          list.sort((a, b) => b.time.compareTo(a.time));
          chats.value = list;
          isLoading.value = false;
        }, onError: _onError);
  }

  ///sare users ko dakhna ha
  void listentoUsers() {
    userListner = FirebaseFirestore.instance
        .collection('users')
        .snapshots()
        .listen((snapshot) {
          final list = <UserModel>[];
          for (final doc in snapshot.docs) {
            final user = UserModel.fromMap(doc.data());
            // apne aap ko aur adhoore data ko list mein na dikhao
            if (user.uid.isEmpty || user.uid == myId) continue;
            list.add(user);
          }
          list.sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
          );
          users.value = list;
          isLoadingUsers.value = false;
        }, onError: _onError);
  }

  void _onError(Object e) {
    debugPrint('Chat list error: $e');
    hasError.value = true;
    isLoading.value = false;
    isLoadingUsers.value = false;
  }

  UserModel? userById(String uid) =>
      users.firstWhereOrNull((user) => user.uid == uid);

  /// Woh chats jin ka doosra user mojood hai
  List<ChatModel> get visibleChats =>
      chats.where((chat) => userById(chat.otherId) != null).toList();

  /// Search: naam ya email se
  List<UserModel> get filteredUsers => filterUsers(users, search.value);

  static List<UserModel> filterUsers(List<UserModel> users, String query) {
    final text = query.trim().toLowerCase();
    return users
        .where(
          (user) =>
              user.name.toLowerCase().contains(text) ||
              user.email.toLowerCase().contains(text),
        )
        .toList();
  }

  /// Start: New chat screen ki jagah chat khulti hai
  void startChat(UserModel user) {
    Get.offNamed(AppRoutes.chat, arguments: user);
  }

  void openChat(UserModel user) {
    Get.toNamed(AppRoutes.chat, arguments: user);
  }

  void goToNewChat() {
    search.value = '';
    Get.to(() => const NewChatView());
  }

  // Logout ke baad purane user ki chats na suni jayein
  @override
  void onClose() {
    chatsListner?.cancel();
    userListner?.cancel();
    super.onClose();
  }
}
