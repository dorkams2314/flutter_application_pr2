import 'package:flutter/foundation.dart';

class NotesSortProvider extends ChangeNotifier {
  bool _newestFirst = false;

  bool get newestFirst => _newestFirst;

  void setNewestFirst(bool newestFirst) {
    if (_newestFirst == newestFirst) return;
    _newestFirst = newestFirst;
    notifyListeners();
  }
}
