import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../services/app_session.dart';
import 'demo_data.dart';

/// TEMPORARY: stands in for the real login while the login screen is
/// disabled (see main.dart). Always "signed in" as a fixed admin so the
/// rest of the app — including the admin-only Manage Machines / QR
/// generation screens — is reachable without going through auth.
/// Remove this and re-enable LoginScreen in main.dart to restore login.
class BypassSession extends ChangeNotifier implements AppSession {
  final AppUser _currentUser = demoAdmin;

  AppUser? get currentUser => _currentUser;
  bool get isSignedIn => true;
  bool get isAdmin => true;
  bool get loading => false;
  String? get error => null;

  Future<bool> signIn(String clockingCardId, String password) async => true;
  Future<void> signOut() async {}
  Future<String> requestPasswordReset(String clockingCardId) async =>
      'Login is temporarily disabled for testing.';
}
