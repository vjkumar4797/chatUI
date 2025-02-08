import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:stomp_dart_client/stomp.dart';
import 'group_chat_screen.dart';
import 'package:http/http.dart' as http;

class HomeScreen extends StatefulWidget {
  final StompClient stompClient;
  final String username;
  const HomeScreen(
      {super.key, required this.stompClient, required this.username});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    _fetchGroups(); // Fetch groups when HomeScreen loads
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Home Screen'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            ElevatedButton(
              onPressed: _showCreateGroupDialog,
              child: Text('Create Group'),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: _groups.length,
                itemBuilder: (ctx, index) => ListTile(
                  title: Text(_groups[index]),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (ctx) => GroupChatScreen(
                          groupName: _groups[index],
                          username: widget.username,
                          stompClient: widget.stompClient,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  final List<String> _groups = [];
  final _groupNameController = TextEditingController();
  final _userNameController = TextEditingController();
  final List<String> _selectedUsers = [];

  void _showCreateGroupDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Create New Group'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _groupNameController,
              decoration: InputDecoration(labelText: 'Group Name'),
            ),
            SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _userNameController,
                    decoration: InputDecoration(labelText: 'Add User'),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.add),
                  onPressed: () {
                    if (_userNameController.text.isNotEmpty) {
                      setState(() {
                        _selectedUsers.add(_userNameController.text);
                        print(_selectedUsers);
                        _userNameController.clear();
                      });
                    }
                  },
                ),
              ],
            ),
            SizedBox(height: 10),
            Wrap(
              spacing: 8.0,
              children: _selectedUsers
                  .map((user) => Chip(
                        label: Text(user),
                        onDeleted: () =>
                            setState(() => _selectedUsers.remove(user)),
                      ))
                  .toList(),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _groupNameController.clear();
              _selectedUsers.clear();
            },
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (_groupNameController.text.isNotEmpty &&
                  _selectedUsers.isNotEmpty) {
                _createGroup(_groupNameController.text, _selectedUsers);
                Navigator.of(context).pop();
                _groupNameController.clear();
                _selectedUsers.clear();
              }
            },
            child: Text('Create'),
          ),
        ],
      ),
    );
  }

  Future<void> _createGroup(String groupName, List<String> users) async {
    final response = await http.post(
      Uri.parse('http://localhost:8080/api/v1/groups'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'groupName': groupName,
        'groupUsers': users,
      }),
    );

    if (response.statusCode == 201) {
      _fetchGroups();
    }
  }

  void _fetchGroups() async {
    final response = await http.get(
      Uri.parse('http://localhost:8080/api/v1/groups/${widget.username}'),
    );

    if (response.statusCode == 200) {
      setState(() {
        _groups.clear();
        final data = jsonDecode(response.body);
        _groups.addAll(List<String>.from(data['groups']));
      });
    }
  }

  @override
  void dispose() {
    _groupNameController.dispose();
    _userNameController.dispose();
    super.dispose();
  }
}
