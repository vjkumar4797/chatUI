import 'package:chat_app/models/group.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/chat_provider.dart';
import '../widgets/message_bubble.dart';
import '../widgets/message_input.dart';

class ChatScreen extends StatelessWidget {
  final Group group;

  const ChatScreen({Key? key, required this.group}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final chatProvider = Provider.of<ChatProvider>(context);
    chatProvider.listenForMessages(group.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(group.name),
      ),
      // ... rest of the existing code ...
    );
  }
}
