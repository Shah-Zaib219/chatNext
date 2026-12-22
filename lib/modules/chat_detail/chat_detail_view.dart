// ============================================================
// STATIC VERSION (dummy data, no controller) - active now
//
// When the controller, models and helpers are ready:
//   1. Delete the STATIC VERSION (from this line down to REAL VERSION).
//   2. Select all lines under REAL VERSION and press Ctrl + /
//      to uncomment them.
// ============================================================

import 'package:chat_nest/app/theme/app_color.dart';
import 'package:chat_nest/app/theme/app_text_styles.dart';
import 'package:chat_nest/modules/chat_detail/chat_detail_controller.dart';
import 'package:chat_nest/widgets/custom_widgets/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Messages screen (static demo data)
class ChatDetailView extends StatelessWidget {
  // static: name is passed directly; the real version gets the user from Get.arguments
  final String name;
  const ChatDetailView({super.key, this.name = 'Ali Khan'});

  // static: dummy messages, newest first (list is reversed)
  static const List<Map<String, dynamic>> dummyMessages = [
    {'text': 'See you tomorrow!', 'isMe': false, 'time': '3:45 PM', 'seen': false},
    {'text': 'Great, I will bring the notes 📒', 'isMe': true, 'time': '3:44 PM', 'seen': true},
    {'text': 'Class is at 10 AM', 'isMe': false, 'time': '3:42 PM', 'seen': false},
    {'text': 'What time is the Flutter class?', 'isMe': true, 'time': '3:40 PM', 'seen': true},
    {'text': 'Hi! 👋', 'isMe': false, 'time': '3:39 PM', 'seen': false},
  ];

  @override
  Widget build(BuildContext context) {
    final controller=Get.put(ChatDetailController());
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            UserAvatar(initial: name[0], isOnline: true, radius: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: AppTextStyles.title),
                  Text('online',
                      style: AppTextStyles.caption
                          .copyWith(color: AppColors.online)),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              reverse: true,
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: dummyMessages.length,
              itemBuilder: (context, i) {
                final msg = dummyMessages[i];
                final bubble = _bubble(context, msg);
                // date chip above the oldest message
                if (i == dummyMessages.length - 1) {
                  return Column(children: [_dateChip('Today'), bubble]);
                }
                return bubble;
              },
            ),
          ),
          _input(),
        ],
      ),
    );
  }

  Widget _bubble(BuildContext context, Map<String, dynamic> msg) {
    final bool isMe = msg['isMe'];
    const radius = Radius.circular(16);
    final timeColor = isMe ? Colors.white70 : AppColors.textSecondary;
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints:
            BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        margin: const EdgeInsets.symmetric(vertical: 3, horizontal: 12),
        padding: const EdgeInsets.fromLTRB(12, 8, 10, 6),
        decoration: BoxDecoration(
          color: isMe ? AppColors.bubbleMe : AppColors.bubbleOther,
          borderRadius: BorderRadius.only(
            topLeft: radius,
            topRight: radius,
            bottomLeft: isMe ? radius : Radius.zero,
            bottomRight: isMe ? Radius.zero : radius,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(msg['text'],
                style: TextStyle(
                    fontSize: 15,
                    color: isMe ? AppColors.textOnPrimary : AppColors.textPrimary)),
            const SizedBox(height: 3),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(msg['time'], style: TextStyle(fontSize: 11, color: timeColor)),
                if (isMe) ...[
                  const SizedBox(width: 4),
                  Icon(
                    msg['seen'] ? Icons.done_all : Icons.done,
                    size: 16,
                    color: msg['seen'] ? AppColors.accent : Colors.white70,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _dateChip(String label) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(label,
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ),
    );
  }

  Widget _input() {
    final controller=Get.put(ChatDetailController());
    return SafeArea(
      child: Container(
        color: AppColors.surface,
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        child: Row(
          children: [
            const Expanded(
              child: TextField(
                minLines: 1,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(hintText: 'Type a message'),
              ),
            ),
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.primary,
              child: IconButton(
                icon: const Icon(Icons.send_rounded, color: Colors.white),
                onPressed: () {
                  controller.send;
                }, // static: does nothing yet
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// REAL VERSION (uses the controller) - uncomment when ready
// ============================================================
// import 'package:chat_nest/app/theme/app_color.dart';
// import 'package:chat_nest/app/theme/app_text_styles.dart';
// import 'package:chat_nest/modules/chat_detail/chat_detail_controller.dart';
// import 'package:chat_nest/widgets/custom_widgets/message_bubble.dart';
// import 'package:chat_nest/widgets/custom_widgets/user_avatar.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
//
// /// Messages screen for one conversation
// class ChatDetailView extends GetView<ChatDetailController> {
//   const ChatDetailView({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         titleSpacing: 0,
//         title: Obx(() {
//           final user = controller.other.value ?? controller.otherUser;
//           return Row(
//             children: [
//               UserAvatar(
//                   initial: user.initial, isOnline: user.isOnline, radius: 18),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(user.name, style: AppTextStyles.title),
//                     Text(
//                       controller.statusText,
//                       style: AppTextStyles.caption.copyWith(
//                         color: controller.otherTyping.value || user.isOnline
//                             ? AppColors.online
//                             : AppColors.textSecondary,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           );
//         }),
//       ),
//       body: Column(
//         children: [
//           Expanded(child: _messages()),
//           _input(),
//         ],
//       ),
//     );
//   }
//
//   Widget _messages() {
//     return Obx(() {
//       if (controller.isLoading.value) {
//         return const Center(child: CircularProgressIndicator());
//       }
//       final list = controller.messages;
//       if (list.isEmpty) {
//         return Center(
//           child: Text('Say hi to ${controller.otherUser.name} 👋',
//               style: AppTextStyles.caption),
//         );
//       }
//       return ListView.builder(
//         reverse: true, // newest message at the bottom
//         padding: const EdgeInsets.symmetric(vertical: 8),
//         itemCount: list.length,
//         itemBuilder: (context, i) {
//           final msg = list[i];
//           return Column(
//             children: [
//               if (controller.showDateHeader(i)) DateHeader(date: msg.createdAt),
//               MessageBubble(
//                 message: msg,
//                 isMe: msg.senderId == controller.myId,
//                 onLongPress: () => controller.confirmDelete(msg),
//               ),
//             ],
//           );
//         },
//       );
//     });
//   }
//
//   Widget _input() {
//     return SafeArea(
//       child: Container(
//         color: AppColors.surface,
//         padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
//         child: Row(
//           crossAxisAlignment: CrossAxisAlignment.end,
//           children: [
//             Expanded(
//               child: TextField(
//                 controller: controller.msgCtrl,
//                 onChanged: controller.onTextChanged,
//                 minLines: 1,
//                 maxLines: 5,
//                 textCapitalization: TextCapitalization.sentences,
//                 decoration: const InputDecoration(hintText: 'Type a message'),
//               ),
//             ),
//             const SizedBox(width: 8),
//             Obx(
//               () => CircleAvatar(
//                 radius: 24,
//                 backgroundColor: controller.hasText.value
//                     ? AppColors.primary
//                     : AppColors.border,
//                 child: IconButton(
//                   icon: const Icon(Icons.send_rounded, color: Colors.white),
//                   onPressed: controller.hasText.value ? controller.send : null,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
