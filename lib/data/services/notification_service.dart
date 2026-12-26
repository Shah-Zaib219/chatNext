import 'package:chat_nest/data/models/user_model.dart';
import 'package:chat_nest/firebase_options.dart';
import 'package:chat_nest/modules/chat_detail/chat_detail_controller.dart';
import 'package:chat_nest/modules/chat_detail/chat_detail_view.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';

// Steps for Push notification
// 1- Create firebase project
// 2- Configure Flutter project
// 3- Install Packages
// 4- Download doogle service json file
// 5- Add Permissions
// 6- Notification service file
// 7- Fcm token generation and token saving
// 8- Handle notification on Foreground and Background
//
// Server ko message is shakal mein bhejna hai:
// {
//   "token": "<receiver ka fcmToken>",
//   "notification": { "title": "<sender ka naam>", "body": "<message>" },
//   "data": { "senderId": "<sender ki uid>" },
//   "android": { "priority": "high" }
// }

// App background mein ya band ho to yeh chalta hai.
// Alag isolate mein chalta hai, is liye class ke bahar hona zaroori hai.
@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {
  // "notification" wala message Android khud dikha deta hai.
  // Dobara dikhayenge to do notifications aa jayengi.
  if (message.notification != null) return;

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await NotificationService.setupLocalNotifications();
  await NotificationService.showNotification(message);
}

class NotificationService {
  static final _messaging = FirebaseMessaging.instance;
  static final _local = FlutterLocalNotificationsPlugin();

  // Yahi id AndroidManifest.xml mein bhi likhi hai
  static const _channel = AndroidNotificationChannel(
    'chat_messages',
    'Chat messages',
    description: 'New message notifications',
    importance: Importance.high,
  );

  static bool _launchChecked = false;

  // ---------------- SETUP (main se ek dafa) ----------------
  static Future<void> init() async {
    if (kIsWeb) return; // sirf mobile ke liye
    try {
      FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);

      // Foreground: app khuli ho to Android khud nahi dikhata, hum dikhate hain
      FirebaseMessaging.onMessage.listen((message) {
        if (_isChatOpen(message.data['senderId'])) return;
        showNotification(message);
      });

      // Background: notification par tap kiya
      FirebaseMessaging.onMessageOpenedApp.listen((message) {
        openChat(message.data['senderId']);
      });

      // Firebase token badle to naya save karo
      // ignore: deprecated_member_use
      _messaging.onTokenRefresh.listen(_saveToken);

      await setupLocalNotifications();
    } catch (e) {
      // Notifications ki wajah se app ruk na jaye
      debugPrint('Notification setup error: $e');
    }
  }

  static Future<void> setupLocalNotifications() async {
    await _local.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
      ),
      // Foreground wali notification par tap kiya
      onDidReceiveNotificationResponse: (response) =>
          openChat(response.payload),
    );
    await _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);
  }

  // ---------------- NOTIFICATION DIKHAO ----------------
  static Future<void> showNotification(RemoteMessage message) async {
    final title = message.notification?.title ?? message.data['title'];
    final body = message.notification?.body ?? message.data['body'];
    if (title == null && body == null) return;

    final String? senderId = message.data['senderId'];
    await _local.show(
      // Ek sender ki ek hi notification: nayi purani ki jagah le leti hai
      id: (senderId ?? message.messageId ?? '').hashCode & 0x7fffffff,
      title: title,
      body: body,
      payload: senderId,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }

  // ---------------- TAP: CHAT KHOLO ----------------
  // App band thi aur notification par tap se khuli. Home khulne ke baad call hota hai.
  static Future<void> openLaunchNotification() async {
    if (kIsWeb || _launchChecked) return;
    _launchChecked = true;
    try {
      final message = await _messaging.getInitialMessage();
      if (message != null) {
        await openChat(message.data['senderId']);
        return;
      }
      final launch = await _local.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) {
        await openChat(launch!.notificationResponse?.payload);
      }
    } catch (e) {
      debugPrint('Launch notification error: $e');
    }
  }

  static Future<void> openChat(String? senderId) async {
    if (senderId == null || senderId.isEmpty) return;
    if (FirebaseAuth.instance.currentUser == null) return;
    if (_isChatOpen(senderId)) return;

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(senderId)
          .get();
      if (!doc.exists) return;

      // Kisi aur ki chat khuli ho to pehle woh band karo, aur us ke controller
      // ke hatne ka intezar karo. Warna nayi screen par purani chat aayegi.
      if (Get.isRegistered<ChatDetailController>()) {
        Get.until((route) => route.isFirst);
        for (var i = 0; i < 20; i++) {
          if (!Get.isRegistered<ChatDetailController>()) break;
          await Future.delayed(const Duration(milliseconds: 50));
        }
      }
      Get.to(
        () => const ChatDetailView(),
        arguments: UserModel.fromMap(doc.data()!),
      );
    } catch (e) {
      debugPrint('Open chat error: $e');
    }
  }

  static bool _isChatOpen(String? senderId) {
    return Get.isRegistered<ChatDetailController>() &&
        Get.find<ChatDetailController>().otherUser.value.uid == senderId;
  }

  // ---------------- TOKEN ----------------
  /// Asks for notification permission and returns this device's FCM token.
  /// Returns null if the token could not be generated.
  static Future<String?> generateToken() async {
    try {
      await _messaging.requestPermission();
      // register() returns an installation ID, not an FCM token, so keep getToken().
      // ignore: deprecated_member_use
      final token = await _messaging.getToken();
      if (kDebugMode) debugPrint('FCM token: $token');
      return token;
    } catch (e) {
      debugPrint('FCM token error: $e');
      return null;
    }
  }

  // Token banao aur logged in user ke Firestore data mein save karo
  static Future<void> generateAndSaveToken() async {
    final token = await generateToken();
    if (token != null) await _saveToken(token);
  }

  static Future<void> _saveToken(String token) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'fcmToken': token,
      });
    } catch (e) {
      debugPrint('FCM token save error: $e');
    }
  }
}
