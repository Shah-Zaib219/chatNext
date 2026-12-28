import 'package:firebase_core/firebase_core.dart';

// Firebase ke error ko aisi line mein badlo jo user samajh sake
String friendlyError(Object error) {
  if (error is! FirebaseException) {
    return 'Something went wrong. Please try again.';
  }
  switch (error.code) {
    case 'invalid-credential':
    case 'wrong-password':
    case 'user-not-found':
      return 'Incorrect email or password';
    case 'email-already-in-use':
      return 'An account with this email already exists';
    case 'invalid-email':
      return 'Enter a valid email';
    case 'weak-password':
      return 'Choose a stronger password';
    case 'user-disabled':
      return 'This account has been disabled';
    case 'too-many-requests':
      return 'Too many attempts. Please try again later.';
    case 'network-request-failed':
    case 'unavailable':
      return 'No internet connection';
    case 'permission-denied':
      return 'You do not have permission to do this';
    default:
      return 'Something went wrong. Please try again.';
  }
}
