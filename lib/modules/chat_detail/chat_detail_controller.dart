import 'dart:async';

import 'package:chat_nest/app/utils/error_messages.dart';
import 'package:chat_nest/app/utils/helpers.dart';
import 'package:chat_nest/app/utils/validators.dart';
import 'package:chat_nest/data/models/message_model.dart';
import 'package:chat_nest/data/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChatDetailController extends GetxController with WidgetsBindingObserver {
  static const deletedText = 'This message was deleted';

  String myId = '';
  String chatId = '';
  late Rx<UserModel> otherUser;

  final messages = <MessageModel>[].obs; // nayi pehle
  final isLoding = true.obs;
  final hasError = false.obs;
  final otherTyping = false.obs;
  final hasText = false.obs;

  final msgCtrl = TextEditingController();
  bool iAmTyping = false;

  //Listner
  StreamSubscription? messageListener;
  StreamSubscription? typingListener;
  StreamSubscription? userListner;

  @override
  void onInit() {
    super.onInit();
    myId = FirebaseAuth.instance.currentUser!.uid;
    otherUser = (Get.arguments as UserModel).obs;
    chatId = makeChatId(myId, otherUser.value.uid);
    WidgetsBinding.instance.addObserver(this);

    listenToMessages();
    listentoTyping();
    listenToOtherUser();
  }

  static String makeChatId(String a, String b) {
    if (a.compareTo(b) < 0) return '${a}_$b';
    return '${b}_$a';
  }

  void listenToMessages() {
    messageListener = FirebaseDatabase.instance
        .ref('chats/$chatId/messages')
        .onValue
        .listen(
          (event) {
            final list = <MessageModel>[];
            final data = event.snapshot.value;
            if (data is Map) {
              data.forEach((messageId, value) {
                if (value is! Map) return;
                final msg = MessageModel.fromMap(messageId, value);
                if (msg.senderId.isNotEmpty) list.add(msg);
              });
            }
            list.sort((a, b) => b.time.compareTo(a.time));
            messages.value = list;

            isLoding.value = false;
            markAsSeen();
          },
          onError: (Object e) {
            debugPrint('Messages error: $e');
            hasError.value = true;
            isLoding.value = false;
          },
        );
  }

  void listentoTyping() {
    typingListener = FirebaseDatabase.instance
        .ref('userChats/$myId/$chatId/typing')
        .onValue
        .listen(
          (event) => otherTyping.value = event.snapshot.value == true,
          onError: (Object e) => debugPrint('Typing error: $e'),
        );
  }

  void listenToOtherUser() {
    userListner = FirebaseFirestore.instance
        .collection('users')
        .doc(otherUser.value.uid)
        .snapshots()
        .listen((doc) {
          if (doc.exists) otherUser.value = UserModel.fromMap(doc.data()!);
        }, onError: (Object e) => debugPrint('Other user error: $e'));
  }

  // Naam ke neeche ka status
  String get statusText {
    if (otherTyping.value) return 'Typing...';
    if (otherUser.value.isOnline) return 'Online';
    return formatLastSeen(otherUser.value.lastSeen);
  }

  // ---------------- SEEN ----------------
  void markAsSeen() {
    // App background mein ho to user ne message parha nahi
    final state = WidgetsBinding.instance.lifecycleState;
    if (state != null && state != AppLifecycleState.resumed) return;

    final updates = <String, dynamic>{};
    for (final msg in messages) {
      if (msg.senderId != myId && !msg.seen) {
        updates['chats/$chatId/messages/${msg.id}/seen'] = true;
        updates['notifications/$myId/${msg.id}_${msg.senderId}/read'] = true;
      }
    }

    if (updates.isEmpty) return;
    updates['userChats/$myId/$chatId/unread'] = 0;
    FirebaseDatabase.instance
        .ref()
        .update(updates)
        .catchError((Object e) => debugPrint('Seen error: $e'));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      markAsSeen(); // background mein aaye hue messages
      onTextChanged(msgCtrl.text);
    } else if (state == AppLifecycleState.paused) {
      _setTyping(false);
    }
  }

  // ---------------- TYPING ----------------
  void onTextChanged(String value) {
    final typing = value.trim().isNotEmpty;
    hasText.value = typing;

    // Pehle message se pehle typing nahi bhejte
    // (warna doosre ki list mein khali row ban jayegi)
    if (messages.isEmpty) return;
    _setTyping(typing);
  }

  void _setTyping(bool typing) {
    if (iAmTyping == typing) return;
    iAmTyping = typing;
    FirebaseDatabase.instance
        .ref('userChats/${otherUser.value.uid}/$chatId/typing')
        .set(typing)
        .catchError((Object e) => debugPrint('Typing error: $e'));
  }

  // ---------------- SEND ----------------
  Future<void> send() async {
    final text = msgCtrl.text.trim();
    if (text.isEmpty) return;
    if (text.length > Validators.maxMessageLength) {
      Get.snackbar(
        'Message too long',
        'Maximum ${Validators.maxMessageLength} characters',
      );
      return;
    }
    msgCtrl.clear();
    hasText.value = false;
    iAmTyping = false;

    final otherId = otherUser.value.uid;
    final db = FirebaseDatabase.instance.ref();
    final messageId = db.child('chats/$chatId/messages').push().key!;
    final now = DateTime.now().millisecondsSinceEpoch;

    try {
      // Message, dono ki chat list aur notification: sab ek hi update mein
      await db.update({
        'chats/$chatId/messages/$messageId': {
          'senderId': myId,
          'text': text,
          'time': now,
          'seen': false,
          'deleted': false,
        },

        //Meri chat ki rows
        'userChats/$myId/$chatId/otherId': otherId,
        'userChats/$myId/$chatId/lastMessage': text,
        'userChats/$myId/$chatId/lastSenderId': myId,
        'userChats/$myId/$chatId/time': now,

        //Next person ki chat ki rows
        'userChats/$otherId/$chatId/otherId': myId,
        'userChats/$otherId/$chatId/lastMessage': text,
        'userChats/$otherId/$chatId/lastSenderId': myId,
        'userChats/$otherId/$chatId/time': now,
        'userChats/$otherId/$chatId/unread': ServerValue.increment(1),
        'userChats/$otherId/$chatId/typing': false,

        'notifications/$otherId/${messageId}_$myId': {
          'senderId': myId,
          'receiverId': otherId,
          'text': text,
          'time': now,
          'read': false,
        },
      });
    } catch (e) {
      // Likha hua message zaya na ho: wapas box mein daal do
      if (!isClosed && msgCtrl.text.isEmpty) {
        msgCtrl.text = text;
        hasText.value = true;
      }
      Get.snackbar('Message not sent', friendlyError(e));
    }
  }

  // ---------------- DELETE ----------------
  void confirmDelete(MessageModel msg) {
    if (msg.senderId != myId || msg.deleted) return; // sirf apna message

    Get.closeAllSnackbars(); // warna dialog ke button pehle snackbar band karte hain
    Get.defaultDialog(
      title: 'Delete message',
      middleText: 'This message will be deleted for both of you.',
      textConfirm: 'Delete',
      textCancel: 'Cancel',
      onConfirm: () {
        Get.back();
        deleteMessage(msg);
      },
    );
  }

  Future<void> deleteMessage(MessageModel msg) async {
    final otherId = otherUser.value.uid;
    final updates = <String, dynamic>{
      'chats/$chatId/messages/${msg.id}/text': deletedText,
      'chats/$chatId/messages/${msg.id}/deleted': true,
      'notifications/$otherId/${msg.id}_$myId/text': deletedText,
    };
    // Aakhri message tha to chat list mein bhi badlo
    if (messages.isNotEmpty && msg.id == messages.first.id) {
      updates['userChats/$myId/$chatId/lastMessage'] = deletedText;
      updates['userChats/$otherId/$chatId/lastMessage'] = deletedText;
    }
    try {
      await FirebaseDatabase.instance.ref().update(updates);
    } catch (e) {
      Get.snackbar('Message not deleted', friendlyError(e));
    }
  }

  @override
  void onClose() {
    _setTyping(false); // warna doosre ko "Typing..." dikhta rahega
    WidgetsBinding.instance.removeObserver(this);
    messageListener?.cancel();
    typingListener?.cancel();
    userListner?.cancel();
    msgCtrl.dispose();
    super.onClose();
  }
}
