import 'dart:async';

import 'package:chat_nest/data/models/notification_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:get/get.dart';

class NotificationsController extends GetxController {
  String myId='';
  final notifications=<NotificationModel>[].obs;
  final isLoading=true.obs;


  StreamSubscription? notificationsListner;
  @override
  void onInit(){
    super.onInit();
    myId=FirebaseAuth.instance.currentUser!.uid;
    listenToNotifications();

  }


  void listenToNotifications(){
    // Aakhri 50 notifications
    notificationsListner=FirebaseDatabase.instance.ref('notifications/$myId').limitToLast(50).onValue.listen((event){
      final list=<NotificationModel>[];
      final data=event.snapshot.value;
      if(data is Map){
        data.forEach((id, value){
          final item=NotificationModel.fromMap(id, value);
          if(item.senderId.isNotEmpty) list.add(item);
        });
      }
      list.sort((a,b)=>b.time.compareTo(a.time)); // nayi upar
      notifications.value=list;
      isLoading.value=false;
    });
  }

  @override
  void onClose(){
    notificationsListner?.cancel();
    super.onClose();
  }
}
