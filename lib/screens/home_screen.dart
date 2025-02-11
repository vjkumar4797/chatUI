import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/websocket/websocket_bloc.dart';
import '../blocs/websocket/websocket_state.dart';
import '../blocs/websocket/websocket_event.dart';
import 'group_chat_screen.dart';
import 'package:http/http.dart' as http;

class HomeScreen extends StatefulWidget {
  final String username;
  const HomeScreen({super.key, required this.username});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<String> _groups = [];
  final _groupNameController = TextEditingController();
  final _userNameController = TextEditingController();
  final List<String> _selectedUsers = [];

  @override
  void initState() {
    super.initState();
    _fetchGroups();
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
            title: const Text('Home Screen'),
          ),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                ElevatedButton(
                  onPressed: _showCreateGroupDialog,
                  child: const Text('Create Group'),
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
      },
    );
  }

  void _showCreateGroupDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create New Group'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _groupNameController,
              decoration: const InputDecoration(labelText: 'Group Name'),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _userNameController,
                    decoration: const InputDecoration(labelText: 'Add User'),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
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
            const SizedBox(height: 10),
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
            child: const Text('Cancel'),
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
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  Future<void> _createGroup(String groupName, List<String> users) async {
    final response = await http.post(
      Uri.parse('http://10.0.2.2:8080/api/v1/groups'),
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
      Uri.parse('http://10.0.2.2:8080/api/v1/groups/${widget.username}'),
    );

    if (response.statusCode == 200) {
      setState(() {
        _groups.clear();
        final data = jsonDecode(response.body);
        _groups.addAll(List<String>.from(data['groups']));

        // Subscribe to all groups when they are fetched
        for (String groupName in _groups) {
          context.read<WebSocketBloc>().add(SubscribeToGroup(groupName));
        }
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
