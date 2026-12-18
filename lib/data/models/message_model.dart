class MessageModel {
  String id;
  String senderId;
  String text;
  DateTime time;
  bool seen;
  bool deleted;
MessageModel({
  required this.id,
  required this.senderId,
  required this.text, 
  required this.time,
  required this.seen,
  required this.deleted
});



factory MessageModel.fromMap(String id, Map map){
  return MessageModel(id: id,
  senderId: map['senderId']??'',
  text: map['text']??'',
  time: DateTime.fromMicrosecondsSinceEpoch(map['time']??0),
  seen: map['seen']??false,
  deleted: map['deleted']??false
  );
}

}