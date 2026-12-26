class NotificationModel {
  String id;
  String senderId;
  String? receiverId;
  String text;
  DateTime time;
  bool read;

NotificationModel({
  required this.id,
  required this.senderId,
   this.receiverId,
  required this.text,
  required this.time,
  required this.read
});


factory NotificationModel.fromMap(String id, Map map){
  return NotificationModel(id: id,
  senderId: map['senderId']??'',
  receiverId: map['receiverId']??'',
  text: map['text']??'',
  time: DateTime.fromMillisecondsSinceEpoch(map['time']??0),
  read: map['read'] ?? false,
  );

}

}