import 'package:chat_nest/data/models/user_model.dart';
import 'package:chat_nest/data/services/local_db_service.dart';
import 'package:get/get.dart';

class HomeController extends GetxController {
  // TODO: write the code from document section 6.5

  final tabIndex = 0.obs;
  final int totalUnread = 8;
  UserModel? profile;
 String name = '';
 String email = '';
   String uid = '';
  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }

  // SQLite se user lao aur uska sara data print karo
  Future<void> loadProfile() async {
    profile = await LocalDbService.getUser();
    if (profile == null) {
      print('No user found in local DB');
        name = 'profile';
  email = 'demo@chatnest.com';
    uid = 'demo-user-id-123';
      return;
    }
    uid=profile!.uid;
    print('uid: ${profile!.uid}');
    name=profile!.name;
    print('name: ${profile!.name}');
    email=profile!.email;
    print('email: ${profile!.email}');
    print('isOnline: ${profile!.isOnline}');
    print('createdAt: ${profile!.createdAt}');
    print('lastSeen: ${profile!.lastSeen}');
    print('initial: ${profile!.initial}');
  }


  



  // Tab Change Logic
  void changeTab(int index) {
    tabIndex.value = index;
  }
}
