import 'package:uuid/uuid.dart';

class Common {
  static const Uuid _uuid = Uuid();

  static String generateUuid() {
    return _uuid.v4();
  }
}
