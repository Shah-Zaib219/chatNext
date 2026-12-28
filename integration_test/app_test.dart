// Poori app ka test: asli screens, local Firebase emulator, aur doosra user Bob.
// Asli Firebase project ko haath nahi lagta. Chalane ka tareeqa: README.md
import 'package:chat_nest/data/services/firebase_emulator.dart';
import 'package:chat_nest/firebase_options.dart';
import 'package:chat_nest/main.dart' as app;
import 'package:chat_nest/modules/chat_detail/chat_detail_controller.dart';
import 'package:chat_nest/widgets/custom_widgets/custom_button.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('full app flow with two users', (tester) async {
    // Is ke bina test asli project mein accounts bana dega
    if (!useFirebaseEmulator) {
      fail('Run with --dart-define=USE_FIREBASE_EMULATOR=true');
    }

    void step(String name) => debugPrint('=== STEP: $name');

    Future<void> until(
      Future<bool> Function() check,
      String what, {
      bool pump = true,
    }) async {
      final end = DateTime.now().add(const Duration(seconds: 15));
      while (!await check()) {
        if (DateTime.now().isAfter(end)) {
          final texts = find.byType(Text).hitTestable().evaluate();
          final shown = texts.map((e) => (e.widget as Text).data).toList();
          fail('Timed out: $what\nOn screen: $shown');
        }
        if (pump) {
          await tester.pump(const Duration(milliseconds: 100));
        } else {
          await Future<void>.delayed(const Duration(milliseconds: 100));
        }
      }
    }

    Future<void> see(Finder f) =>
        until(() async => f.hitTestable().evaluate().isNotEmpty, 'see $f');
    Future<void> gone(Finder f) =>
        until(() async => f.hitTestable().evaluate().isEmpty, 'gone $f');
    Future<void> settle() async {
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> tap(Finder f) async {
      await see(f);
      await settle(); // screen ka animation khatam ho
      await tester.tap(f.hitTestable().first);
      await tester.pump();
    }

    Finder field(String hint) => find.widgetWithText(TextField, hint);
    Future<void> type(String hint, String text) async {
      await see(field(hint));
      // Warna usi field mein dobara likhna nazar-andaz ho jata hai
      binding.focusedEditable = null;
      await tester.enterText(field(hint).hitTestable(), text);
      await tester.pump();
    }

    Future<void> submit() async {
      FocusManager.instance.primaryFocus?.unfocus();
      await settle();
      await tester.ensureVisible(find.byType(CustomButton));
      await tap(find.byType(CustomButton));
    }

    final stamp = DateTime.now().millisecondsSinceEpoch;
    final aliceEmail = 'alice$stamp@test.com';
    final bobEmail = 'bob$stamp@test.com';
    final bobName = 'Bob $stamp';

    step('app starts at login');
    await app.main();
    await FirebaseAuth.instance.signOut();
    await see(find.text('Welcome back'));

    step('bob signs up on his own phone');
    final bobApp = await Firebase.initializeApp(
      name: 'bob',
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await connectToEmulator(app: bobApp);
    final bobAuth = FirebaseAuth.instanceFor(app: bobApp);
    final bobDb = FirebaseDatabase.instanceFor(app: bobApp);
    final bobStore = FirebaseFirestore.instanceFor(app: bobApp);
    final bobId = (await bobAuth.createUserWithEmailAndPassword(
      email: bobEmail,
      password: 'secret1',
    )).user!.uid;
    final bobDoc = bobStore.collection('users').doc(bobId);
    await bobDoc.set({
      'uid': bobId,
      'name': bobName,
      'email': bobEmail,
      'isOnline': true,
      'createdAt': stamp,
      'lastSeen': stamp,
      'fcmToken': '',
    });

    step('login validation');
    await submit();
    await see(find.text('Email is required'));
    await see(find.text('Password is required'));
    await type('Email address', 'not-an-email');
    await type('Password', '123');
    await submit();
    await see(find.text('Enter a valid email'));
    await see(find.text('Minimum 6 characters'));
    await tap(find.text('Forgot password?'));
    await see(find.text('Enter your email address first'));
    await gone(find.text('Enter your email address first'));
    await type('Email address', bobEmail);
    await type('Password', 'wrong-password');
    await submit();
    await see(find.text('Incorrect email or password'));

    step('signup link works while a snackbar is open; signup validation');
    await tap(find.text('Sign up'));
    await see(find.text('Create account'));
    await submit();
    await see(find.text('Name is required'));
    await see(find.text('Confirm your password'));
    await gone(find.text('Incorrect email or password'));
    await type('Full name', 'Alice Test');
    await type('Email address', bobEmail);
    await type('Password', 'secret1');
    await type('Confirm password', 'secret2');
    await submit();
    await see(find.text('Passwords do not match'));
    await type('Confirm password', 'secret1');
    await submit();
    await see(find.text('An account with this email already exists'));

    step('back to login while the snackbar is open, then sign up');
    await tester.ensureVisible(find.text('Log in'));
    await tap(find.text('Log in'));
    await see(find.text('Welcome back'));
    await tap(find.text('Sign up'));
    await type('Full name', 'Alice Test');
    await type('Email address', aliceEmail);
    await type('Password', 'secret1');
    await type('Confirm password', 'secret1');
    await submit();
    await see(find.text('No chats yet'));
    expect(tester.widget<Badge>(find.byType(Badge)).isLabelVisible, isFalse);
    final aliceId = FirebaseAuth.instance.currentUser!.uid;
    final chatId = ChatDetailController.makeChatId(aliceId, bobId);

    Future<Object?> bobReads(String path) async =>
        (await bobDb.ref(path).get()).value;
    Future<String> bobSends(String text) async {
      final id = bobDb.ref('chats/$chatId/messages').push().key!;
      final now = DateTime.now().millisecondsSinceEpoch;
      await bobDb.ref().update({
        'chats/$chatId/messages/$id': {
          'senderId': bobId,
          'text': text,
          'time': now,
          'seen': false,
          'deleted': false,
        },
        for (final p in ['$aliceId/$chatId', '$bobId/$chatId']) ...{
          'userChats/$p/otherId': p.startsWith(aliceId) ? bobId : aliceId,
          'userChats/$p/lastMessage': text,
          'userChats/$p/lastSenderId': bobId,
          'userChats/$p/time': now,
        },
        'userChats/$aliceId/$chatId/unread': ServerValue.increment(1),
        'notifications/$aliceId/${id}_$bobId': {
          'senderId': bobId,
          'receiverId': aliceId,
          'text': text,
          'time': now,
          'read': false,
        },
      });
      return id;
    }

    step('new chat search');
    await tap(find.byType(FloatingActionButton));
    await see(find.text(bobName));
    await type('Search by name or email', 'zzzzz');
    await see(find.text('No users found'));
    await type('Search by name or email', bobEmail.toUpperCase());
    await tap(find.text(bobName));
    await see(find.textContaining('Say hi to'));
    await see(find.text('Online'));

    step('no typing row before first message; empty message not sent');
    await type('Type a message', '   ');
    await tester.tap(find.byIcon(Icons.send_rounded));
    await type('Type a message', 'Hello Bob');
    await settle();
    expect(await bobReads('userChats/$bobId/$chatId'), isNull);

    step('send');
    await tap(find.byIcon(Icons.send_rounded));
    await see(find.text('Hello Bob'));
    await see(find.byIcon(Icons.done));
    await until(
      () async => await bobReads('userChats/$bobId/$chatId/unread') == 1,
      'bob unread 1',
    );
    final sent = (await bobReads('chats/$chatId/messages') as Map);
    expect(sent.length, 1);
    final firstId = sent.keys.first as String;
    expect(
      (await bobReads('notifications/$bobId/${firstId}_$aliceId')
          as Map)['text'],
      'Hello Bob',
    );

    step('seen ticks');
    await bobDb.ref('chats/$chatId/messages/$firstId/seen').set(true);
    await see(find.byIcon(Icons.done_all));

    step('typing both ways, cleared on leaving the chat');
    await bobDb.ref('userChats/$aliceId/$chatId/typing').set(true);
    await see(find.text('Typing...'));
    await bobDb.ref('userChats/$aliceId/$chatId/typing').set(false);
    await see(find.text('Online'));
    await bobDoc.update({'isOnline': false});
    await see(find.textContaining('last seen today'));
    await type('Type a message', 'half written');
    await until(
      () async => await bobReads('userChats/$bobId/$chatId/typing') == true,
      'bob sees typing',
    );
    await tester.pageBack();
    await see(find.text('You: Hello Bob'));
    await until(
      () async => await bobReads('userChats/$bobId/$chatId/typing') == false,
      'typing cleared',
    );

    step('incoming messages: chat list, bell badge, notifications tab');
    await bobSends('one');
    await bobSends('two');
    await see(find.text('two'));
    await until(
      () async => find
          .descendant(of: find.byType(Badge), matching: find.text('2'))
          .evaluate()
          .isNotEmpty,
      'badge 2',
    );
    await tap(find.text('Notifications'));
    await see(find.text('New message from $bobName'));
    await tap(find.text('one'));
    await see(field('Type a message'));
    await see(find.text('two'));
    await until(
      () async =>
          await bobReads('chats/$chatId/messages')
              .then((m) => (m as Map).values.every((v) => v['seen'] == true)),
      'all seen',
    );

    step('messages are not marked seen while app is in background');
    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      binding.handleAppLifecycleStateChanged(s);
    }
    final away = await bobSends('are you there?');
    await Future<void>.delayed(const Duration(seconds: 2));
    expect(await bobReads('chats/$chatId/messages/$away/seen'), isFalse);
    final aliceDoc = bobStore.collection('users').doc(aliceId);
    expect((await aliceDoc.get()).data()!['isOnline'], isFalse);
    for (final s in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      binding.handleAppLifecycleStateChanged(s);
    }
    await see(find.text('are you there?'));
    await until(
      () async => await bobReads('chats/$chatId/messages/$away/seen') == true,
      'seen after resume',
    );

    step('delete: only own messages, for both users');
    await tester.longPress(find.text('two'));
    await settle();
    expect(find.text('Delete message'), findsNothing);
    await type('Type a message', 'oops');
    await tap(find.byIcon(Icons.send_rounded));
    await see(find.text('oops'));
    await settle();
    await tester.longPress(find.text('oops'));
    await tap(find.text('Delete'));
    await see(find.text('This message was deleted'));
    expect(find.text('oops'), findsNothing);
    await gone(find.text('Delete message'));
    await until(
      () async =>
          await bobReads('userChats/$bobId/$chatId/lastMessage') ==
          'This message was deleted',
      'bob sees deletion',
    );

    step('database rules block bad writes');
    Future<void> denied(String what, Future<void> Function() action) async {
      try {
        await action();
      } on FirebaseException catch (e) {
        // get() par plugin code 'unknown' deta hai, asli wajah message mein hoti hai
        expect(
          '${e.code} ${e.message}'.toLowerCase(),
          matches(RegExp('permission[- ]denied')),
          reason: what,
        );
        return;
      }
      fail('Rules allowed: $what');
    }

    final msgs = 'chats/$chatId/messages';
    await denied(
      'forged sender',
      () => bobDb.ref('$msgs/x').set({
        'senderId': aliceId,
        'text': 'x',
        'time': 1,
        'seen': false,
        'deleted': false,
      }),
    );
    await denied(
      'too long',
      () => bobDb.ref('$msgs/x').set({
        'senderId': bobId,
        'text': 'x' * 2001,
        'time': 1,
        'seen': false,
        'deleted': false,
      }),
    );
    await denied(
      'edit others text',
      () => bobDb.ref('$msgs/$firstId/text').set('hacked'),
    );
    await denied(
      'delete others message',
      () => bobDb.ref('$msgs/$firstId/deleted').set(true),
    );
    await denied('remove message', () => bobDb.ref('$msgs/$firstId').remove());
    await denied('strangers chat', () => bobDb.ref('chats/a_b').get());
    await denied(
      'others chat list',
      () => bobDb.ref('userChats/$aliceId').get(),
    );
    await denied(
      'others notifications',
      () => bobDb.ref('notifications/$aliceId').get(),
    );
    await denied('others profile', () => aliceDoc.update({'name': 'Hacked'}));

    step('logout and login again');
    await tester.pageBack();
    await tap(find.text('Profile'));
    await see(find.text('Alice Test'));
    await tap(find.text('Log out'));
    await see(find.text('Are you sure you want to log out?'));
    await tap(find.text('Log out').last);
    await see(find.text('Welcome back'));
    expect(FirebaseAuth.instance.currentUser, isNull);
    final loggedOut = (await aliceDoc.get()).data()!;
    expect(loggedOut['isOnline'], isFalse);
    expect(loggedOut['fcmToken'], '');
    await type('Email address', ' ${aliceEmail.toUpperCase()} ');
    await type('Password', 'secret1');
    await submit();
    await see(find.text('You: This message was deleted'));
    step('done');
  }, timeout: const Timeout(Duration(minutes: 5)));
}
