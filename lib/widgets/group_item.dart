import 'package:flutter/material.dart';
import '../models/group.dart';
import '../screens/chat_screen.dart';

class GroupItem extends StatelessWidget {
  final Group group;

  const GroupItem({Key? key, required this.group}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(group.name),
      subtitle: Text('${group.users.length} members'),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (ctx) => ChatScreen(group: group),
          ),
        );
      },
    );
  }
}
