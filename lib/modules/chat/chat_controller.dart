import 'package:get/get.dart';

class ChatController extends GetxController {
  // TODO: write the code from document section 6.8
    List<Map<String, dynamic>> dummyChats = [
    {'name': 'Ali Khan', 'message': 'See you tomorrow!', 'time': '3:45 PM', 'unread': 2, 'online': true},
    {'name': 'Ayesha Malik', 'message': 'You: Thanks for the notes', 'time': '1:10 PM', 'unread': 0, 'online': false},
    {'name': 'Hamza Raza', 'message': 'typing...', 'time': '11:02 AM', 'unread': 1, 'online': true},
    {'name': 'Sara Ahmed', 'message': 'Okay, done 👍', 'time': 'Yesterday', 'unread': 0, 'online': false},
  ];
}
