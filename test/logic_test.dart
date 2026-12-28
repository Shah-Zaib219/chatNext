import 'package:chat_nest/app/utils/error_messages.dart';
import 'package:chat_nest/app/utils/helpers.dart';
import 'package:chat_nest/app/utils/validators.dart';
import 'package:chat_nest/data/models/chat_model.dart';
import 'package:chat_nest/data/models/message_model.dart';
import 'package:chat_nest/data/models/notification_model.dart';
import 'package:chat_nest/data/models/user_model.dart';
import 'package:chat_nest/modules/chat/chat_controller.dart';
import 'package:chat_nest/modules/chat_detail/chat_detail_controller.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';

UserModel user(String name, String email) =>
    UserModel.fromMap({'uid': name, 'name': name, 'email': email});

void main() {
  group('Validators', () {
    test('name', () {
      expect(Validators.name(null), 'Name is required');
      expect(Validators.name('   '), 'Name is required');
      expect(Validators.name(' ab '), 'Minimum 3 characters');
      expect(Validators.name('a' * 51), 'Maximum 50 characters');
      expect(Validators.name('a' * 50), isNull);
      expect(Validators.name(' Ali Khan '), isNull);
    });

    test('email', () {
      expect(Validators.email(''), 'Email is required');
      expect(Validators.email('ali'), 'Enter a valid email');
      expect(Validators.email('ali@'), 'Enter a valid email');
      expect(Validators.email(' ali@test.com '), isNull);
    });

    test('password', () {
      expect(Validators.password(''), 'Password is required');
      expect(Validators.password('12345'), 'Minimum 6 characters');
      expect(Validators.password('123456'), isNull);
    });

    test('confirm password', () {
      expect(Validators.confirmPassword('', ''), 'Confirm your password');
      expect(
        Validators.confirmPassword('123457', '123456'),
        'Passwords do not match',
      );
      expect(Validators.confirmPassword('123456', '123456'), isNull);
    });
  });

  test('friendlyError hides raw Firebase text', () {
    String forCode(String code) =>
        friendlyError(FirebaseException(plugin: 'x', code: code));
    expect(forCode('invalid-credential'), 'Incorrect email or password');
    expect(
      forCode('email-already-in-use'),
      'An account with this email already exists',
    );
    expect(forCode('network-request-failed'), 'No internet connection');
    expect(forCode('some-new-code'), isNot(contains('some-new-code')));
    expect(friendlyError(StateError('secret')), isNot(contains('secret')));
  });

  group('Date helpers', () {
    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day - 1, 21, 5);

    test('formatTime handles midnight and noon', () {
      expect(formatTime(DateTime(2026, 1, 1, 0, 5)), '12:05 AM');
      expect(formatTime(DateTime(2026, 1, 1, 12, 0)), '12:00 PM');
      expect(formatTime(DateTime(2026, 1, 1, 21, 5)), '9:05 PM');
    });

    test('today, yesterday and older', () {
      expect(formatDayLabel(now), 'Today');
      expect(formatDayLabel(yesterday), 'Yesterday');
      expect(formatChatTime(now), formatTime(now));
      expect(formatChatTime(yesterday), 'Yesterday');
      expect(formatChatTime(DateTime(2020, 12, 18)), '18/12/2020');
      expect(formatLastSeen(yesterday), 'last seen yesterday at 9:05 PM');
    });
  });

  group('Models', () {
    test('missing fields fall back to safe values', () {
      expect(ChatModel.fromMap('c', {}).unread, 0);
      expect(ChatModel.fromMap('c', {}).typing, isFalse);
      expect(MessageModel.fromMap('m', {}).seen, isFalse);
      expect(NotificationModel.fromMap('n', {}).read, isFalse);
      expect(UserModel.fromMap({}).initial, '?');
    });

    test('UserModel survives toMap/fromMap, and SQLite 1/0', () {
      final original = UserModel(
        uid: 'u1',
        name: 'ali',
        email: 'ali@test.com',
        isOnline: true,
        createdAt: DateTime(2026, 1, 1),
        lastSeen: DateTime(2026, 1, 2),
        fcmToken: 't',
      );
      expect(UserModel.fromMap(original.toMap()).toMap(), original.toMap());
      expect(UserModel.fromMap({'isOnline': 1}).isOnline, isTrue);
      expect(UserModel.fromMap({'isOnline': 0}).isOnline, isFalse);
      expect(original.initial, 'A');
    });
  });

  test('chat id is the same for both users', () {
    expect(ChatDetailController.makeChatId('a', 'b'), 'a_b');
    expect(ChatDetailController.makeChatId('b', 'a'), 'a_b');
  });

  test('new chat search matches name or email', () {
    final users = [user('Ali', 'x@test.com'), user('Sara', 'ali2@test.com')];
    List<String> names(String q) =>
        ChatController.filterUsers(users, q).map((u) => u.name).toList();
    expect(names(''), ['Ali', 'Sara']);
    expect(names(' ALI '), ['Ali', 'Sara']);
    expect(names('sara'), ['Sara']);
    expect(names('zzz'), isEmpty);
  });
}
