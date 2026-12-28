import 'package:chat_nest/modules/chat/chat_view.dart';
import 'package:chat_nest/modules/home/home_controller.dart';
import 'package:chat_nest/modules/home/profile_tab.dart';
import 'package:chat_nest/modules/notifications/notifications_controller.dart';
import 'package:chat_nest/modules/notifications/notifications_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';



class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
  final controller=Get.find<HomeController>();
  final notifications=Get.find<NotificationsController>();

    return  Obx(
      ()=>
     Scaffold(
      body: IndexedStack(
        index: controller.tabIndex.value,
        children: const [
          ChatView(),
          NotificationsView(),
          ProfileTab(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: controller.tabIndex.value,
        onTap: controller.changeTab ,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            activeIcon: Icon(Icons.chat_bubble),
            label: 'Chats',
          ),
          BottomNavigationBarItem(
            icon: Badge(
              isLabelVisible: notifications.unreadCount > 0,
              label: Text('${notifications.unreadCount}'),
              child: const Icon(Icons.notifications_outlined),
            ),
            activeIcon: const Icon(Icons.notifications),
            label: 'Notifications',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
     )
    );
  }
}
