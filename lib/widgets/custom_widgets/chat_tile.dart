// ============================================================
// This widget needs the models (data/models) and helpers
// (app/utils/helpers.dart). It is commented out for now so the
// project has no errors.
// When models + helpers are written: select all lines below
// and press Ctrl + / to uncomment.
// ============================================================
// import 'package:chat_nest/app/theme/app_color.dart';
// import 'package:chat_nest/app/theme/app_text_styles.dart';
// import 'package:chat_nest/app/utils/helpers.dart';
// import 'package:chat_nest/data/models/chat_model.dart';
// import 'package:chat_nest/data/models/user_model.dart';
// import 'package:chat_nest/widgets/custom_widgets/user_avatar.dart';
// import 'package:flutter/material.dart';
//
// /// One row in the chat list
// class ChatTile extends StatelessWidget {
//   final ChatModel chat;
//   final UserModel user;
//   final String myId;
//   final VoidCallback onTap;
//
//   const ChatTile({
//     super.key,
//     required this.chat,
//     required this.user,
//     required this.myId,
//     required this.onTap,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     final unread = chat.unreadFor(myId);
//     final otherTyping = chat.isTyping(user.uid);
//     final preview =
//         chat.lastSenderId == myId ? 'You: ${chat.lastMessage}' : chat.lastMessage;
//
//     return ListTile(
//       onTap: onTap,
//       contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
//       leading: UserAvatar(initial: user.initial, isOnline: user.isOnline),
//       title: Text(user.name, style: AppTextStyles.title.copyWith(fontSize: 16)),
//       subtitle: Text(
//         otherTyping ? 'typing...' : preview,
//         maxLines: 1,
//         overflow: TextOverflow.ellipsis,
//         style: TextStyle(
//           color: otherTyping ? AppColors.secondary : AppColors.textSecondary,
//           fontWeight: unread > 0 ? FontWeight.w600 : FontWeight.w400,
//         ),
//       ),
//       trailing: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         crossAxisAlignment: CrossAxisAlignment.end,
//         children: [
//           Text(
//             formatChatListTime(chat.lastMessageTime),
//             style: AppTextStyles.caption.copyWith(
//               color: unread > 0 ? AppColors.primary : AppColors.textSecondary,
//             ),
//           ),
//           const SizedBox(height: 6),
//           if (unread > 0)
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
//               decoration: BoxDecoration(
//                 color: AppColors.primary,
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: Text(
//                 unread > 99 ? '99+' : '$unread',
//                 style: const TextStyle(color: Colors.white, fontSize: 12),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
// }
