class ChatModel {
  final String id;
  final String otherId;
  final String lastMessage;
  final String lastSenderId;
  final DateTime time;
  final int unread; // mere liye kitne naye messages
  final bool typing; // doosra user type kar raha hai?

  ChatModel({
    required this.id,
    required this.otherId,
    required this.lastMessage,
    required this.lastSenderId,
    required this.time,
    required this.unread,
    required this.typing,
  });

  ///Map

  factory ChatModel.fromMap(String id, Map map) {
    return ChatModel(
      id: id,
      otherId: map['otherId'] ?? '',
      lastMessage: map['lastMessage'] ?? '',
      lastSenderId: map['lastSenderId'] ?? '',
      time: DateTime.fromMillisecondsSinceEpoch(map['time'] ?? 0),
      unread: map['unread'] ?? 0,
      typing: map['typing'] ?? false,
    );
  }
}
