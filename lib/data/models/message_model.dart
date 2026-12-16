class MessageModel {


  final String id;
  final String senderId;
  final String text;
  final DateTime createdAt;
  final bool isSeen;
  final bool isDeleted;


MessageModel({
  required this.id,
  required this.senderId,
  required this.text,
  required this.createdAt,
  required this.isSeen,
  required this.isDeleted,
});

}