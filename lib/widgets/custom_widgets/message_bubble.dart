// ============================================================
// This widget needs the models (data/models) and helpers
// (app/utils/helpers.dart). It is commented out for now so the
// project has no errors.
// When models + helpers are written: select all lines below
// and press Ctrl + / to uncomment.
// ============================================================
// import 'package:chat_nest/app/theme/app_color.dart';
// import 'package:chat_nest/app/utils/helpers.dart';
// import 'package:chat_nest/data/models/message_model.dart';
// import 'package:flutter/material.dart';
//
// /// One chat message. One tick = sent, two ticks = seen.
// class MessageBubble extends StatelessWidget {
//   final MessageModel message;
//   final bool isMe;
//   final VoidCallback? onLongPress;
//
//   const MessageBubble({
//     super.key,
//     required this.message,
//     required this.isMe,
//     this.onLongPress,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     const radius = Radius.circular(16);
//     final textColor = isMe ? AppColors.textOnPrimary : AppColors.textPrimary;
//     final timeColor = isMe ? Colors.white70 : AppColors.textSecondary;
//
//     return Align(
//       alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
//       child: GestureDetector(
//         onLongPress: onLongPress,
//         child: Container(
//           constraints: BoxConstraints(
//             maxWidth: MediaQuery.of(context).size.width * 0.75,
//           ),
//           margin: const EdgeInsets.symmetric(vertical: 3, horizontal: 12),
//           padding: const EdgeInsets.fromLTRB(12, 8, 10, 6),
//           decoration: BoxDecoration(
//             color: isMe ? AppColors.bubbleMe : AppColors.bubbleOther,
//             borderRadius: BorderRadius.only(
//               topLeft: radius,
//               topRight: radius,
//               bottomLeft: isMe ? radius : Radius.zero,
//               bottomRight: isMe ? Radius.zero : radius,
//             ),
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.end,
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Text(
//                 message.text,
//                 style: TextStyle(
//                   fontSize: 15,
//                   color: message.isDeleted ? timeColor : textColor,
//                   fontStyle:
//                       message.isDeleted ? FontStyle.italic : FontStyle.normal,
//                 ),
//               ),
//               const SizedBox(height: 3),
//               Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Text(formatTime(message.createdAt),
//                       style: TextStyle(fontSize: 11, color: timeColor)),
//                   if (isMe) ...[
//                     const SizedBox(width: 4),
//                     Icon(
//                       message.isSeen ? Icons.done_all : Icons.done,
//                       size: 16,
//                       color: message.isSeen ? AppColors.accent : Colors.white70,
//                     ),
//                   ],
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// /// "Today" / "Yesterday" / date chip between messages
// class DateHeader extends StatelessWidget {
//   final DateTime date;
//   const DateHeader({super.key, required this.date});
//
//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: Container(
//         margin: const EdgeInsets.symmetric(vertical: 10),
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
//         decoration: BoxDecoration(
//           color: AppColors.surface,
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: AppColors.border),
//         ),
//         child: Text(formatDateHeader(date),
//             style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
//       ),
//     );
//   }
// }
