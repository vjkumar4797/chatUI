import 'package:chat_app/providers/group_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CreateGroupDialog extends StatefulWidget {
  @override
  _CreateGroupDialogState createState() => _CreateGroupDialogState();
}

class _CreateGroupDialogState extends State<CreateGroupDialog> {
  final _groupNameController = TextEditingController();
  List<String> _selectedUsers = [];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Create New Group'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _groupNameController,
            decoration: InputDecoration(labelText: 'Group Name'),
          ),
          SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _addUser,
            icon: Icon(Icons.add),
            label: Text('Add User'),
          ),
          if (_selectedUsers.isNotEmpty)
            Wrap(
              children: _selectedUsers
                  .map((user) => Chip(
                        label: Text(user),
                        onDeleted: () => _removeUser(user),
                      ))
                  .toList(),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _createGroup,
          child: Text('Create'),
        ),
      ],
    );
  }

  void _addUser() {
    // Show user selection dialog
  }

  void _removeUser(String user) {
    setState(() {
      _selectedUsers.remove(user);
    });
  }

  void _createGroup() {
    if (_groupNameController.text.isEmpty) return;

    // Create group using provider
    final groupProvider = Provider.of<GroupProvider>(context, listen: false);
    groupProvider.createGroup(
      _groupNameController.text,
      _selectedUsers,
    );

    Navigator.of(context).pop();
  }
}
