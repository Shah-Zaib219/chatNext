import 'package:chat_nest/data/models/chat_model.dart';
import 'package:chat_nest/data/models/message_model.dart';
import 'package:chat_nest/data/models/user_model.dart';
import 'package:chat_nest/widgets/custom_widgets/chat_tile.dart';
import 'package:chat_nest/widgets/custom_widgets/message_bubble.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> show(WidgetTester tester, Widget child) =>
    tester.pumpWidget(MaterialApp(home: Scaffold(body: child)));

Widget tile({String sender = 'bob', int unread = 0, bool typing = false}) =>
    ChatTile(
      chat: ChatModel.fromMap('c', {
        'otherId': 'bob',
        'lastMessage': 'Hello',
        'lastSenderId': sender,
        'time': DateTime.now().millisecondsSinceEpoch,
        'unread': unread,
        'typing': typing,
      }),
      user: UserModel.fromMap({'uid': 'bob', 'name': 'Bob'}),
      myId: 'me',
      onTap: () {},
    );

Widget bubble({bool isMe = true, bool seen = false, bool deleted = false}) =>
    MessageBubble(
      message: MessageModel.fromMap('m', {
        'senderId': 'me',
        'text': 'Hello',
        'time': 1000,
        'seen': seen,
        'deleted': deleted,
      }),
      isMe: isMe,
    );

void main() {
  testWidgets('ChatTile preview, unread badge and typing', (tester) async {
    await show(tester, tile());
    expect(find.text('Hello'), findsOneWidget);
    expect(find.text('0'), findsNothing);

    await show(tester, tile(sender: 'me'));
    expect(find.text('You: Hello'), findsOneWidget);

    await show(tester, tile(unread: 5));
    expect(find.text('5'), findsOneWidget);

    await show(tester, tile(unread: 150, typing: true));
    expect(find.text('99+'), findsOneWidget);
    expect(find.text('typing...'), findsOneWidget);
    expect(find.text('Hello'), findsNothing);
  });

  testWidgets('MessageBubble ticks and deleted text', (tester) async {
    await show(tester, bubble());
    expect(find.byIcon(Icons.done), findsOneWidget);

    await show(tester, bubble(seen: true));
    expect(find.byIcon(Icons.done_all), findsOneWidget);

    await show(tester, bubble(isMe: false, seen: true));
    expect(find.byIcon(Icons.done_all), findsNothing);

    await show(tester, bubble(deleted: true));
    expect(find.text('Hello'), findsNothing);
    expect(find.text('This message was deleted'), findsOneWidget);
  });
}
