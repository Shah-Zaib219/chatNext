class ChatModel {
  final String id;
  final String otherId;
  final String lastMessage;
  final String lastSenderId;
  final DateTime time;
  final Map<String, int> unread;
  final Map<String, bool> typing;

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
      // Firebase se Map<Object?, Object?> aata hai, isko sahi type mein badlo
      unread: Map<String, int>.from(map['unread'] ?? {}),
      typing: Map<String, bool>.from(map['typing'] ?? {}),
    );
  }
}
