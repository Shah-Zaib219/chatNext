import 'dart:async';

import 'package:chat_nest/app/routes/app_routes.dart';
import 'package:chat_nest/data/models/user_model.dart';
import 'package:chat_nest/data/services/auth_service.dart';
import 'package:chat_nest/data/services/local_db_service.dart';
import 'package:chat_nest/data/services/notification_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

class HomeController extends GetxController with WidgetsBindingObserver{
  final tabIndex = 0.obs;
 
 final profile=Rxn<UserModel>();
 String myId='';
 StreamSubscription? profileListner;

@override
void onInit(){
  super.onInit();
  myId=FirebaseAuth.instance.currentUser!.uid;
  WidgetsBinding.instance.addObserver(this);

  loadProfile();
  setOnline(true);
  NotificationService.generateAndSaveToken();
}

@override
void onReady(){
  super.onReady();
  // App notification par tap se khuli ho to us ki chat kholo
  NotificationService.openLaunchNotification();
}



Future<void> loadProfile() async{
  profileListner=FirebaseFirestore.instance.collection('users').doc(myId).snapshots().listen((doc){
    if(doc.exists){
    
      profile.value=UserModel.fromMap(doc.data()!);
    }
  }, onError: (Object e) => debugPrint('Profile error: $e'));

  // Internet se aane tak phone wala data dikhao
  final saved=await LocalDbService.getUser();
  profile.value??=saved;



}


void setOnline(bool online){
  FirebaseFirestore.instance.collection('users').doc(myId).update({
    'isOnline': online,
    'lastSeen': DateTime.now().millisecondsSinceEpoch,
  }).catchError((Object e) => debugPrint('Online status error: $e'));

}


 @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if(state==AppLifecycleState.resumed){
      setOnline(true);
    }else if(state==AppLifecycleState.paused){
      setOnline(false);
    }
    super.didChangeAppLifecycleState(state);
  }

  void confirmLogout(){
    Get.closeAllSnackbars(); // warna dialog ke button pehle snackbar band karte hain
    Get.defaultDialog(
      title: "Log Out",
      middleText: "Are you sure you want to log out?",
      textConfirm: 'Log out',
      textCancel: 'Cancel',
      onConfirm: ()async{
        Get.back();
        await AuthService.logout();
        Get.offAllNamed(AppRoutes.login);
      }
    );
  }



  // Tab Change Logic
  void changeTab(int index) {
    tabIndex.value = index;
  }

  @override
  void onClose(){
    WidgetsBinding.instance.removeObserver(this);
    profileListner?.cancel();
    super.onClose();  }
}
