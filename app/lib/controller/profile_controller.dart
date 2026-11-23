import 'package:flutter/foundation.dart';

// Uma função simples para criação 
class ProfileController extends ChangeNotifier {
  String? _name;

  String? get name => _name;
  bool get isSignedIn => _name != null;

  void signIn(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _name = trimmed;
    notifyListeners();
  }

  void signOut() {
    _name = null;
    notifyListeners();
  }
}
