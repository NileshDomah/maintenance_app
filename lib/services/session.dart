import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import 'app_session.dart';
import 'auth_service.dart' show AuthService, PasswordResetOutcome;

/// Holds the signed-in AppUser (with role) for the whole app. Screens
/// read this instead of re-deriving role from Firebase Auth directly,
/// so permission checks are consistent everywhere.
class Session extends ChangeNotifier implements AppSession {
  Session(this._authService) {
    _authService.authStateChanges().listen((user) async {
      if (user == null) {
        _currentUser = null;
        notifyListeners();
        return;
      }
      _currentUser = await _authService.loadCurrentAppUser();
      notifyListeners();
    });
  }

  final AuthService _authService;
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
    _error = null;
    notifyListeners();
    try {
      _currentUser = await _authService.signIn(clockingCardId, password);
      return true;
    } catch (e) {
      _error = _messageFor(e);
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _currentUser = null;
    notifyListeners();
  }

  Future<String> requestPasswordReset(String clockingCardId) async {
    try {
      final outcome = await _authService.requestPasswordReset(clockingCardId);
      switch (outcome) {
        case PasswordResetOutcome.sent:
          return 'Password reset link sent to the recovery email on file.';
        case PasswordResetOutcome.noAccount:
          return 'No account found for this clocking card ID.';
        case PasswordResetOutcome.noRecoveryEmail:
          return 'This account has no recovery email on file. Contact your admin to reset it.';
      }
    } catch (_) {
      return 'Could not send the reset link. Please try again.';
    }
  }

  String _messageFor(Object e) {
    final text = e.toString();
    if (text.contains('user-not-found') || text.contains('wrong-password') ||
        text.contains('invalid-credential')) {
      return 'Incorrect clocking card ID or password.';
    }
    if (text.contains('user-disabled')) {
      return 'This account has been deactivated. Contact your admin.';
    }
    if (text.contains('user-record-missing')) {
      return 'No account record found. Contact your admin.';
    }
    return 'Sign in failed. Please try again.';
  }
}
