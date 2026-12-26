// Ek user ka data (Firestore, SQLite aur screens sab yahi use karte hain)
class UserModel {
  String uid;
  String name;
  String email;
  bool isOnline;
  DateTime createdAt;
  DateTime lastSeen;
  String fcmToken;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.isOnline,
    required this.createdAt,
    required this.lastSeen,
    required this.fcmToken
  });

  // Naam ka pehla harf, avatar mein dikhane ke liye
  String get initial {
    if (name.isEmpty) return '?';
    return name[0].toUpperCase();
  }

  // UserModel ko Map mein badlo (save karne ke liye)
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'isOnline': isOnline,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'lastSeen': lastSeen.millisecondsSinceEpoch,
      'fcmToken': fcmToken
    };
  }

  // Map se UserModel banao (parhne ke liye)
  factory UserModel.fromMap(Map map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      // Firestore mein true/false aata hai, SQLite mein 1/0
      isOnline: map['isOnline'] == true || map['isOnline'] == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      lastSeen: DateTime.fromMillisecondsSinceEpoch(map['lastSeen'] ?? 0),
      fcmToken: map['fcmToken']?? '',
    );
  }
}
