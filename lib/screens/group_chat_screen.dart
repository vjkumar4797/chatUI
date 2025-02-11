import 'dart:convert';
import 'package:chat_app/utils/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/websocket/websocket_bloc.dart';
import '../blocs/websocket/websocket_state.dart';

class GroupChatScreen extends StatefulWidget {
  final String groupName;
  final String username;
  const GroupChatScreen({
    Key? key,
    required this.groupName,
    required this.username,
  }) : super(key: key);

  @override
  State<GroupChatScreen> createState() => _GroupChatScreenState();
}

class _GroupChatScreenState extends State<GroupChatScreen> {
  final List<String> _messages = [];
  final TextEditingController _messageController = TextEditingController();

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
        _messages.insert(0, _messageController.text);
        _messageController.clear();
      });

      final state = context.read<WebSocketBloc>().state;
      if (state is WebSocketConnected) {
        state.stompClient.send(
          destination: '/app/chat',
          body: jsonEncode(message),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WebSocketBloc, WebSocketState>(
      builder: (context, state) {
        if (state is! WebSocketConnected) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(widget.groupName),
          ),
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
      },
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }
}
