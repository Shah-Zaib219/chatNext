class UserModel {
  final String uid;
  final String name;
  final String email;
  final bool isOnline;
  final DateTime createdAt;
  final DateTime lastSeen;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.isOnline = false,
    required this.createdAt,
    required this.lastSeen,
  });

  /// Avatar par dikhne wala pehla harf
  String get initial => name.isEmpty ? '?' : name[0].toUpperCase();

  /// Object -> Map (Firestore aur SQLite dono ke liye).
  /// Dates milliseconds (int) mein save hoti hain.
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'isOnline': isOnline,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'lastSeen': lastSeen.millisecondsSinceEpoch,
    };
  }

  /// Map -> Object
  factory UserModel.fromMap(Map<dynamic, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      // SQLite mein bool nahi hota, wahan 1/0 aata hai
      isOnline: map['isOnline'] == true || map['isOnline'] == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      lastSeen: DateTime.fromMillisecondsSinceEpoch(map['lastSeen'] ?? 0),
    );
  }
}
