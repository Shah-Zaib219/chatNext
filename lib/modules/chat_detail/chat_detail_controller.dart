import 'dart:async';

import 'package:chat_nest/data/models/message_model.dart';
import 'package:chat_nest/data/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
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
void onTextChanged(String value) {
  final typing = value.trim().isNotEmpty;

  hasText.value = typing;

  if (iAmTyping == typing) return;

  iAmTyping = typing;

  FirebaseDatabase.instance
      .ref('userChats/${otherUser.value.uid}/$chatId/typing')
      .set(typing);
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
    // print(messages.value);

    isLoding.value=false;
    markAsSeen();
    });





}
void listentoTyping(){
  typingListener=FirebaseDatabase.instance.ref('userChats/$myId/$chatId/typing').onValue.listen((event){
    otherTyping.value=event.snapshot.value==true;
  });

}

void listenToOtherUser(){
  userListner=FirebaseFirestore.instance.collection('users').doc(otherUser.value.uid).snapshots().listen((doc){
    otherUser.value=UserModel.fromMap(doc.data()!);
  });
}

void markAsSeen(){
  final updates=<String, dynamic>{};
  for(final msg in messages){
    if(msg.senderId!=myId && !msg.seen){
      updates['chats/$chatId/messages/${msg.id}/seen']=true;
      updates['notifications/$myId/${msg.id}_${msg.senderId}/read']=true;
    }
  }

  if(updates.isEmpty) return;
  updates['userChats/$myId/$chatId/unread']=0;
  FirebaseDatabase.instance.ref().update(updates);

}




Future<void> send() async{
  print("send button clicked");
  final text=msgCtrl.text.trim();
  if(text.isEmpty) return;
  msgCtrl.clear();
  hasText.value=false;
  iAmTyping=false;

  final otherId=otherUser.value.uid;
  final db=FirebaseDatabase.instance.ref();
  final messageId=db.child('chats/$chatId/messages').push().key!;
  final now=DateTime.now().millisecondsSinceEpoch;
print("message is $text");
  await db.update({
    'chats/$chatId/messages/$messageId':{
      'senderId': myId,
      'text':text,
      'time': now,
      'seen': false,
      'deleted': false,

    },

    //Meri chat ki rows
      'userChats/$myId/$chatId/otherId': otherId,
      'userChats/$myId/$chatId/lastMessage' : text,
      'userChats/$myId/$chatId/lastSenderId' :myId,
      'userChats/$myId/$chatId/time': now,

    //Next person ki chat ki rows
    'userChats/$otherId/$chatId/otherId': myId,
    'userChats/$otherId/$chatId/lastMessage': text,
    'userChats/$otherId/$chatId/lastSenderId': myId,
    'userChats/$otherId/$chatId/time':now,
    'userChats/$otherId/$chatId/unread': ServerValue.increment(1),
    'userChats/$otherId/$chatId/typing':false,


    'notifications/$otherId/${messageId}_$myId':{
      'senderId': myId,
      
      'receiverId': otherId,
      'text': text,
      'time': now,
      'read': false
    }


  });


}

@override
void onClose(){
  messageListener?.cancel();
  typingListener?.cancel();
  userListner?.cancel();
  msgCtrl.dispose();
  super.onClose();
}

}
