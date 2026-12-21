import 'dart:async';

import 'package:chat_nest/app/routes/app_routes.dart';
import 'package:chat_nest/data/models/chat_model.dart';
import 'package:chat_nest/data/models/user_model.dart';
import 'package:chat_nest/modules/chat/new_chat_view.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:get/get.dart';

class ChatController extends GetxController {
  String myId = '';
  final chats = <ChatModel>[].obs;
  final users = <UserModel>[].obs;

  final search = ''.obs;
  final isLoading = true.obs;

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
    chatsListner=FirebaseDatabase.instance.ref('userChats/$myId').onValue.listen((event){
      final list=<ChatModel>[];
      final data=event.snapshot.value;
      if (data is Map){
        data.forEach((chatId, value){
          final chat=ChatModel.fromMap(chatId, value);
          if(chat.otherId.isNotEmpty) list.add(chat);
        });
      }

      list.sort(((a, b) => b.time.compareTo(a.time)));
      chats.value=list;
      isLoading.value=false;
    });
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
            if (user.uid == myId) continue; // apne aap ko list mein na dikhao
            list.add(user);
          }
        list.sort((a,b)=>a.name.compareTo(b.name));
        users.value=list;
        });
  }


/// Start
  void startChat(UserModel user){
    Get.toNamed(AppRoutes.chat, arguments: user);
  }
  void openChat(UserModel user){
    Get.toNamed(AppRoutes.chat, arguments: user);
  }

  void goToNewChat(){
    search.value='';
    Get.to(()=>const NewChatView());
  }



 


}
