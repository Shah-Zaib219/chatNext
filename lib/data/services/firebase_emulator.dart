import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';

// Testing ke liye: asli Firebase ki jagah PC par chalne wala emulator.
//   flutter run --dart-define=USE_FIREBASE_EMULATOR=true
// Release build mein hamesha band.
const useFirebaseEmulator =
    !kReleaseMode && bool.fromEnvironment('USE_FIREBASE_EMULATOR');

// Android emulator se PC ka address 10.0.2.2 hota hai
Future<void> connectToEmulator({FirebaseApp? app}) async {
  final target = app ?? Firebase.app();
  const host = '10.0.2.2';
  await FirebaseAuth.instanceFor(app: target).useAuthEmulator(host, 9099);
  FirebaseFirestore.instanceFor(app: target).useFirestoreEmulator(host, 8080);
  FirebaseDatabase.instanceFor(app: target).useDatabaseEmulator(host, 9000);
}
