class ChatModel {
  final String id;
  final List<String> members;
  final String lastMessage;
  final String lastSenderId;
  final DateTime lastMessageTime;
  final Map<String, int> unread;
  final Map<String, bool> typing;

    ChatModel({
      required this.id,
      required this.members, 
      required this.lastMessage,
      required this.lastSenderId,
      required this.lastMessageTime,
      required this.unread,
      required this.typing,
    });

String otherUserId(String myId)=>
members.firstWhere((id)=>id!=myId, orElse: ()=>'');







}