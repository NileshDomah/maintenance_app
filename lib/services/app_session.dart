import 'package:flutter/foundation.dart';

import '../models/app_user.dart';

/// Common interface implemented by [Session] (real Firebase-backed auth)
/// and DemoSession (local demo data, no backend). Screens depend on this
/// so they work unchanged in either mode.
abstract class AppSession extends ChangeNotifier {
  AppUser? get currentUser;
  bool get isSignedIn;
  bool get isAdmin;
  bool get loading;
  String? get error;

  Future<bool> signIn(String clockingCardId, String password);
  Future<void> signOut();

  /// Returns a ready-to-show message for the "Forgot password" flow —
  /// covers "no account", "no recovery email on file" and "link sent"
  /// without the caller needing to branch on an error vs. a result.
  Future<String> requestPasswordReset(String clockingCardId);
}
