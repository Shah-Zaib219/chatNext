// ============================================================
// STATIC VERSION (dummy data, no controller) - active now
//
// When the controller, models and helpers are ready:
//   1. Delete the STATIC VERSION (from this line down to REAL VERSION).
//   2. Select all lines under REAL VERSION and press Ctrl + /
//      to uncomment them.
// ============================================================

import 'package:chat_nest/modules/chat/chat_view.dart';
import 'package:chat_nest/modules/home/profile_tab.dart';
import 'package:chat_nest/modules/notifications/notifications_view.dart';
import 'package:flutter/material.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int tabIndex = 0; // static: local state instead of HomeController
  final int totalUnread = 3; // static: dummy unread count

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: tabIndex,
        children: const [
          ChatView(),
          NotificationsView(),
          ProfileTab(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: tabIndex,
        onTap: (i) => setState(() => tabIndex = i),
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            activeIcon: Icon(Icons.chat_bubble),
            label: 'Chats',
          ),
          BottomNavigationBarItem(
            icon: Badge(
              isLabelVisible: totalUnread > 0,
              label: Text('$totalUnread'),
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
    );
  }
}

// ============================================================
// REAL VERSION (uses the controller) - uncomment when ready
// ============================================================
// import 'package:chat_nest/modules/chat/chat_controller.dart';
// import 'package:chat_nest/modules/chat/chat_view.dart';
// import 'package:chat_nest/modules/home/home_controller.dart';
// import 'package:chat_nest/modules/home/profile_tab.dart';
// import 'package:chat_nest/modules/notifications/notifications_view.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
//
// class HomeView extends GetView<HomeController> {
//   const HomeView({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     final chatCtrl = Get.find<ChatController>();
//
//     return Obx(
//       () => Scaffold(
//         body: IndexedStack(
//           index: controller.tabIndex.value,
//           children: const [
//             ChatView(),
//             NotificationsView(),
//             ProfileTab(),
//           ],
//         ),
//         bottomNavigationBar: BottomNavigationBar(
//           currentIndex: controller.tabIndex.value,
//           onTap: controller.changeTab,
//           items: [
//             const BottomNavigationBarItem(
//               icon: Icon(Icons.chat_bubble_outline),
//               activeIcon: Icon(Icons.chat_bubble),
//               label: 'Chats',
//             ),
//             BottomNavigationBarItem(
//               icon: Badge(
//                 isLabelVisible: chatCtrl.totalUnread > 0,
//                 label: Text('${chatCtrl.totalUnread}'),
//                 child: const Icon(Icons.notifications_outlined),
//               ),
//               activeIcon: const Icon(Icons.notifications),
//               label: 'Notifications',
//             ),
//             const BottomNavigationBarItem(
//               icon: Icon(Icons.person_outline),
//               activeIcon: Icon(Icons.person),
//               label: 'Profile',
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
