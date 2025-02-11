import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../models/message.dart';

class ChatProvider with ChangeNotifier {
  final WebSocketChannel _channel = WebSocketChannel.connect(
    Uri.parse('ws://localhost:8080/chat'), // Replace with your server URL
  );

  final List<Message> _messages = [];

  List<Message> get messages => _messages;

  void sendMessage(String sender, String content) {
    final message = Message(
      sender: sender,
      content: content,
      // timestamp: DateTime.now(),
    );

    _channel.sink.add(jsonEncode(message.toJson()));
    _messages.add(message);
    notifyListeners();
  }

  void listenForMessages(String id) {
    _channel.stream.listen((data) {
      final decodedData = jsonDecode(data);
      final message = Message.fromJson(decodedData);
      _messages.add(message);
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _channel.sink.close();
    super.dispose();
  }
}
