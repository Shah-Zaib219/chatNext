import 'package:chat_nest/data/models/user_model.dart';
import 'package:chat_nest/data/services/local_db_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Firebase Auth + Firestore ka saara kaam yahan hai.
/// Controllers sirf is class ko call karte hain.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final CollectionReference<Map<String, dynamic>> _usersRef =
      FirebaseFirestore.instance.collection('users');

  /// Abhi logged in user ka uid (logged out ho to null)
  String? get currentUid => _auth.currentUser?.uid;

  // ---------------- SIGNUP ----------------
  Future<UserModel> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    // 1. Firebase Auth mein account banao
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = cred.user!.uid;
    await cred.user!.updateDisplayName(name);

    // 2. User ka data Firestore mein save karo: users/<uid>
    final now = DateTime.now();
    final user = UserModel(
      uid: uid,
      name: name,
      email: email,
      isOnline: true,
      createdAt: now,
      lastSeen: now,
    );
    await _usersRef.doc(uid).set(user.toMap());

    // 3. SQLite mein bhi save karo
    await LocalDbService.instance.saveUser(user);
    return user;
  }

  // ---------------- LOGIN ----------------
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    // 1. Firebase Auth se login
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = cred.user!.uid;

    // 2. Firestore se user ka data lao
    final doc = await _usersRef.doc(uid).get();
    final now = DateTime.now();
    UserModel user;
    if (doc.exists && doc.data() != null) {
      user = UserModel.fromMap(doc.data()!);
      await _usersRef.doc(uid).update({
        'isOnline': true,
        'lastSeen': now.millisecondsSinceEpoch,
      });
    } else {
      // Purana account jiska document nahi bana: ab bana do
      user = UserModel(
        uid: uid,
        name: cred.user!.displayName ?? '',
        email: cred.user!.email ?? email,
        isOnline: true,
        createdAt: now,
        lastSeen: now,
      );
      await _usersRef.doc(uid).set(user.toMap());
    }

    // 3. SQLite mein bhi save karo
    await LocalDbService.instance.saveUser(user);
    return user;
  }

  // ---------------- LOGOUT ----------------
  Future<void> logout() async {
    final uid = currentUid;
    if (uid != null) {
      try {
        // Internet na ho to 3 second baad aage barho, logout na ruke
        await _usersRef.doc(uid).update({
          'isOnline': false,
          'lastSeen': DateTime.now().millisecondsSinceEpoch,
        }).timeout(const Duration(seconds: 3));
      } catch (_) {
        // Status update na bhi ho, logout phir bhi hoga
      }
    }
    await LocalDbService.instance.clearUser();
    await _auth.signOut();
  }

  // ---------------- LOGIN CHECK ----------------
  /// Firebase Auth aur SQLite, dono mein ek hi user hona chahiye
  Future<bool> isLoggedIn() async {
    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) return false;
    final localUser = await LocalDbService.instance.getUser();
    return localUser?.uid == firebaseUser.uid;
  }

  // ---------------- PASSWORD RESET ----------------
  Future<void> sendPasswordReset(String email) {
    return _auth.sendPasswordResetEmail(email: email);
  }

  /// Firebase ke error codes ko simple message mein badlo
  String errorMessage(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'email-already-in-use':
          return 'Yeh email pehle se registered hai';
        case 'invalid-email':
          return 'Email sahi nahi hai';
        case 'weak-password':
          return 'Password kam az kam 6 characters ka ho';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Email ya password ghalat hai';
        case 'network-request-failed':
          return 'Internet connection check karein';
        case 'too-many-requests':
          return 'Bohat zyada koshishein, thori der baad try karein';
        case 'operation-not-allowed':
          return 'Firebase mein Email/Password sign-in enable nahi';
      }
      return e.message ?? 'Kuch ghalat ho gaya';
    }
    // Firestore ke errors (FirebaseAuthException ke baad check karna zaroori)
    if (e is FirebaseException) {
      switch (e.code) {
        case 'permission-denied':
          return 'Firestore rules ne rok diya';
        case 'unavailable':
          return 'Internet connection check karein';
      }
      return e.message ?? 'Kuch ghalat ho gaya';
    }
    return 'Kuch ghalat ho gaya';
  }
}
