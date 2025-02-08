import 'dart:convert';

import 'package:chat_app/models/message.dart';
import 'package:chat_app/utils/common.dart';
import 'package:flutter/material.dart';
import 'package:stomp_dart_client/stomp.dart';
import 'package:uuid/uuid.dart';

class GroupChatScreen extends StatefulWidget {
  final String groupName;
  final String username;
  final StompClient stompClient;
  const GroupChatScreen({
    Key? key,
    required this.groupName,
    required this.stompClient,
    required this.username,
  }) : super(key: key);

  @override
  State<GroupChatScreen> createState() => _GroupChatScreenState();
}

class _GroupChatScreenState extends State<GroupChatScreen> {
  final List<String> _messages = [];
  final TextEditingController _messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    print(widget.groupName);
    widget.stompClient.subscribe(
      destination: '/topic/group/${widget.groupName}',
      callback: (frame) {
        final message = Message.fromJson(jsonDecode(frame.body!));
        print(message);
        setState(() {
          _messages.add(message.content);
        });
      },
    );
  }

  void _sendMessage() {
    if (_messageController.text.isNotEmpty) {
      final message = {
        'messageId': Common.generateUuid(),
        'sender': widget.username,
        'groupName': widget.groupName,
        'content': _messageController.text,
        'messageType': 'TEXT',
      };
      setState(() {
        _messages.insert(
            0, _messageController.text); // Insert at the top (reverse order)
        _messageController.clear();
      });
      widget.stompClient
          .send(destination: '/app/chat', body: jsonEncode(message));
      _messageController.clear();
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.groupName)),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              reverse: true,
              itemCount: _messages.length,
              itemBuilder: (context, index) => ListTile(
                title: Text(_messages[index]),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(controller: _messageController),
                ),
                IconButton(
                    onPressed: _sendMessage, icon: const Icon(Icons.send)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
