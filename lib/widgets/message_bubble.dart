import 'package:flutter/material.dart';

class MessageBubble extends StatelessWidget {
  final String content;
  final String sender;
  final DateTime timestamp;

  const MessageBubble(this.content, this.sender, this.timestamp, {Key? key})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isMe = sender == "Me"; // Adjust logic for determining "Me"

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.all(10),
        margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
        decoration: BoxDecoration(
          color: isMe ? Colors.blue : Colors.grey[300],
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              sender,
              style: TextStyle(
                  fontSize: 12, color: isMe ? Colors.white : Colors.black),
            ),
            Text(
              content,
              style: TextStyle(
                  fontSize: 16, color: isMe ? Colors.white : Colors.black),
            ),
            Text(
              "${timestamp.hour}:${timestamp.minute}",
              style: TextStyle(
                  fontSize: 10, color: isMe ? Colors.white70 : Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}
