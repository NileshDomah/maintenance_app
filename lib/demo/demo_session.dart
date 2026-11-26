import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../services/app_session.dart';
import 'demo_data.dart';

/// Stands in for Session while no Firebase project is connected. Accepts
/// clocking card "0001" as the admin demo account and any other value as
/// the technician demo account; any password is accepted.
class DemoSession extends ChangeNotifier implements AppSession {
  AppUser? _currentUser;
  bool _loading = false;
  String? _error;

  AppUser? get currentUser => _currentUser;
  bool get isSignedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get loading => _loading;
  String? get error => _error;

  Future<bool> signIn(String clockingCardId, String password) async {
    _loading = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 400));
    final card = clockingCardId.trim();
    if (card == demoAdmin.clockingCardId) {
      _currentUser = demoAdmin;
    } else if (card == demoOperator.clockingCardId) {
      _currentUser = demoOperator;
    } else {
      _currentUser = demoTechnician;
    }
    _loading = false;
    notifyListeners();
    return true;
  }

  Future<void> signOut() async {
    _currentUser = null;
    notifyListeners();
  }

  Future<String> requestPasswordReset(String clockingCardId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return 'Demo mode: no real email is sent. Connect a Firebase project to enable password reset.';
  }
}
