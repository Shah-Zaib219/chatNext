import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';

class LoginController extends GetxController {
  final LoginForm=GlobalKey<FormState>();

  final emailctrl=TextEditingController();
  final passwordctrl=TextEditingController();


 final isloading=false.obs;
 final hidepassword=true.obs;


void togglePassword() {
  hidepassword.value=!hidepassword.value;
}


String? validateEmail(String? email){
  if(email==null || email.isEmpty) return 'Email is required';
  if(!GetUtils.isEmail(email.trim())) return 'Enter a valid email';
  return null;
}

Future<void> login() async{
  if(!LoginForm.currentState!.validate()) return;

  isloading.value=true;
  await Future.delayed(const Duration(seconds: 2));
  isloading.value=false;

  Get.snackbar('Success', 'Logged in successfully');
}


}