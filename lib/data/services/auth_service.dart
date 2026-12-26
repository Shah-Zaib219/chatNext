import 'package:chat_nest/data/models/user_model.dart';
import 'package:chat_nest/data/services/local_db_service.dart';
import 'package:chat_nest/data/services/notification_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Signup, login, logout aur login check.
// Har function static hai: AuthService.login(...) se seedha call karein.
class AuthService {
  static final auth = FirebaseAuth.instance;
  static final usersRef = FirebaseFirestore.instance.collection('users');

  // ---------------- SIGNUP ----------------
  static Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    // 1. Firebase Auth mein account banao
    final result = await auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = result.user!.uid;

    // 2. User ka data Firestore mein save karo: users/<uid>
final  token= await NotificationService.generateToken();
print("FCM TOken: $token");

    final user = UserModel(
      uid: uid,
      name: name,
      email: email,
      isOnline: true,
      createdAt: DateTime.now(),
      lastSeen: DateTime.now(),
      fcmToken: token ?? '',
    );
    await usersRef.doc(uid).set(user.toMap());

    // 3. Phone ke SQLite mein bhi save karo
    await LocalDbService.saveUser(user);
  }

  // ---------------- LOGIN ----------------
  static Future<void> login({
    required String email,
    required String password,
  }) async {
    // 1. Firebase Auth se login
    final result = await auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = result.user!.uid;

    // 2. Firestore se user ka data lao
    final doc = await usersRef.doc(uid).get();
    final token = await NotificationService.generateToken();
    UserModel user;
    if (doc.exists) {
      user = UserModel.fromMap(doc.data()!);
    } else {
      // Purana account jis ka Firestore data nahi bana tha
      user = UserModel(
        uid: uid,
        name: result.user!.displayName ?? 'User',
        email: email,
        isOnline: true,
        createdAt: DateTime.now(),
        lastSeen: DateTime.now(),
        fcmToken: token ?? '',
      );
    }

    // 3. Online kar ke Firestore aur SQLite dono mein save karo
    user.isOnline = true;
    user.lastSeen = DateTime.now();
    // Is phone ka naya token. Na mile to purana hi rehne do.
    if (token != null) user.fcmToken = token;
    await usersRef.doc(uid).set(user.toMap());
    await LocalDbService.saveUser(user);
  }

  // ---------------- LOGOUT ----------------
  static Future<void> logout() async {
    final uid = auth.currentUser?.uid;
    if (uid != null) {
      try {
        // Offline likho. Internet na ho to 3 second baad chhor do.
        await usersRef.doc(uid).update({
          'isOnline': false,
          'fcmToken': '', // logout ke baad is phone par notification na aaye
          'lastSeen': DateTime.now().millisecondsSinceEpoch,
        }).timeout(const Duration(seconds: 3));
      } catch (e) {
        // Offline na likha ja sake tab bhi logout hona chahiye
      }
    }
    await LocalDbService.clearUser();
    await auth.signOut();
  }

  // ---------------- LOGIN CHECK ----------------
  // Firebase aur SQLite dono mein wahi user ho to logged in hai
  static Future<bool> isLoggedIn() async {
    final firebaseUser = auth.currentUser;
    final localUser = await LocalDbService.getUser();
    if (firebaseUser == null || localUser == null) return false;
    return firebaseUser.uid == localUser.uid;
  }

  // ---------------- PASSWORD RESET ----------------
  static Future<void> resetPassword(String email) async {
    await auth.sendPasswordResetEmail(email: email);
  }
}
