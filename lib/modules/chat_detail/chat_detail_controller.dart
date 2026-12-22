import 'dart:async';

import 'package:chat_nest/data/models/message_model.dart';
import 'package:chat_nest/data/models/user_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChatDetailController extends GetxController {
  String myId='';
  String chatId='';
  late Rx<UserModel> otherUser;
     
final messages=<MessageModel>[].obs;
final isLoding=true.obs;
final otherTyping=false.obs;
final hasText=false.obs;

final msgCtrl=TextEditingController();
bool iAmTyping=false;

//Listner

StreamSubscription? messageListener;
StreamSubscription? typingListener;
StreamSubscription? userListner;


@override

void onInit(){
super.onInit();
myId=FirebaseAuth.instance.currentUser!.uid;
otherUser=(Get.arguments as UserModel).obs;
chatId=makeChatId(myId, otherUser.value.uid);


listenToMessages();
listentoTyping();
listenToOtherUser();
}

String makeChatId(String a, String b){
  if(a.compareTo(b)<0) return '${a}_$b';
  return '${b}_$a';
}


void listenToMessages(){
    messageListener=FirebaseDatabase.instance.ref('chats/$chatId/messages').onValue.listen((event){
      final list=<MessageModel>[];
      final data=event.snapshot.value;
      if(data is Map){
        data.forEach((messageId, value){
          list.add(MessageModel.fromMap(messageId, value));
        });
      }
    list.sort((a,b)=>b.time.compareTo(a.time));
    messages.value=list;
    isLoding.value=false;
    markAsSeen();
    });





}
void listentoTyping(){

}

void listenToOtherUser(){}

void markAsSeen(){}




Future<void> send() async{
  final text=msgCtrl.text.trim();
  if(text.isEmpty) return;
  msgCtrl.clear();
  hasText.value=false;
  iAmTyping=false;

  final otherId=otherUser.value.uid;
  final db=FirebaseDatabase.instance.ref();
  final messageId=db.child('chats/$chatId/messages').push().key!;
  final now=DateTime.now().millisecondsSinceEpoch;
print(text);
  await db.update({
    'chats/$chatId/messages/$messageId':{
      'senderId': myId,
      'text':text,
      'time': now,
      'seen': false,
      'deleted': false,

    }
  });


}

}
