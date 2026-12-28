import 'package:get/get.dart';

// Login, signup aur chat ke saare checks ek jagah.
// Sahi ho to null, warna error ka text.
class Validators {
  Validators._();

  static const int maxNameLength = 50;
  static const int minPasswordLength = 6; // Firebase bhi 6 hi mangta hai
  static const int maxMessageLength = 2000; // database.rules.json mein bhi yahi

  static String? name(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Name is required';
    if (text.length < 3) return 'Minimum 3 characters';
    if (text.length > maxNameLength) return 'Maximum $maxNameLength characters';
    return null;
  }

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Email is required';
    if (!GetUtils.isEmail(text)) return 'Enter a valid email';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < minPasswordLength) {
      return 'Minimum $minPasswordLength characters';
    }
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) return 'Confirm your password';
    if (value != password) return 'Passwords do not match';
    return null;
  }
}
