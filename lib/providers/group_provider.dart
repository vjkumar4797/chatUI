import 'package:flutter/foundation.dart';
import '../models/group.dart';

class GroupProvider with ChangeNotifier {
  final List<Group> _groups = [];
  List<Group> get groups => [..._groups];

  void createGroup(String name, List<String> users) {
    final group = Group(
      id: DateTime.now().toString(),
      name: name,
      users: users,
    );
    _groups.add(group);
    notifyListeners();
  }
}
