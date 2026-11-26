import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';

import '../models/app_user.dart';
import '../models/user_role.dart';

/// Employees sign in with their clocking card identifier, not an email.
/// Each account is backed by a Firebase Auth user whose email is an
/// internal, immutable, randomly-generated address — never derived from
/// the clocking card id. A small `card_lookup/{clockingCardId}` Firestore
/// collection (publicly readable, admin-writable only) maps the card id
/// to that email, so an admin can reassign someone's clocking card number
/// later without touching their actual account/email/password.
class AuthService {
  AuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  static const _uuid = Uuid();
  static const _internalDomain = 'clockingcard.rtknits.internal';

  static String _normalize(String clockingCardId) => clockingCardId.trim().toLowerCase();

  /// An account only has a real email (and so only supports self-service
  /// password reset) when an admin gave it one when creating the account.
  static bool _isInternalEmail(String email) => email.endsWith('@$_internalDomain');

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentFirebaseUser => _auth.currentUser;

  Future<AppUser> signIn(String clockingCardId, String password) async {
    final lookup = await _firestore
        .collection('card_lookup')
        .doc(_normalize(clockingCardId))
        .get();
    if (!lookup.exists) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'No account found for this clocking card ID.',
      );
    }
    final email = lookup.data()!['email'] as String;

    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = credential.user!.uid;
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) {
      throw FirebaseAuthException(
        code: 'user-record-missing',
        message: 'No account record found for this user.',
      );
    }
    final user = AppUser.fromMap(uid, doc.data()!);
    if (!user.active) {
      await _auth.signOut();
      throw FirebaseAuthException(
        code: 'user-disabled',
        message: 'This account has been deactivated.',
      );
    }
    return user;
  }

  Future<void> signOut() => _auth.signOut();

  /// Looks up the clocking card's account and, if it has a real recovery
  /// email on file, sends that account's Firebase password-reset email.
  /// Returns a user-facing status the UI can display directly, since
  /// "no account", "no recovery email" and "sent" all need different
  /// messages but none of them are errors the caller needs to branch on.
  Future<PasswordResetOutcome> requestPasswordReset(String clockingCardId) async {
    final lookup = await _firestore
        .collection('card_lookup')
        .doc(_normalize(clockingCardId))
        .get();
    if (!lookup.exists) return PasswordResetOutcome.noAccount;

    final email = lookup.data()!['email'] as String;
    if (_isInternalEmail(email)) return PasswordResetOutcome.noRecoveryEmail;

    await _auth.sendPasswordResetEmail(email: email);
    return PasswordResetOutcome.sent;
  }

  /// Admin-only: creates a new account. Must be called while signed in
  /// as an admin; Firestore security rules re-check the caller's role
  /// server-side regardless of what the client enforces. [recoveryEmail]
  /// is optional — without one, this account has no self-service password
  /// reset and an admin has to reset it by hand.
  Future<AppUser> createAccount({
    required String clockingCardId,
    required String password,
    required String name,
    required UserRoleInput role,
    String? recoveryEmail,
  }) async {
    final email = (recoveryEmail != null && recoveryEmail.trim().isNotEmpty)
        ? recoveryEmail.trim()
        : '${_uuid.v4()}@$_internalDomain';
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = credential.user!.uid;
    final user = AppUser(
      uid: uid,
      clockingCardId: clockingCardId.trim(),
      name: name.trim(),
      role: role.toRole(),
    );
    await _firestore.collection('users').doc(uid).set(user.toMap());
    await _firestore
        .collection('card_lookup')
        .doc(_normalize(clockingCardId))
        .set({'email': email, 'uid': uid});
    return user;
  }

  /// Admin-only: reassigns an existing account to a different clocking
  /// card number, leaving the underlying email/password untouched.
  Future<void> reassignClockingCard({
    required String uid,
    required String oldClockingCardId,
    required String newClockingCardId,
  }) async {
    final oldDoc = await _firestore
        .collection('card_lookup')
        .doc(_normalize(oldClockingCardId))
        .get();
    final email = oldDoc.data()!['email'] as String;
    await _firestore
        .collection('card_lookup')
        .doc(_normalize(newClockingCardId))
        .set({'email': email, 'uid': uid});
    await _firestore.collection('card_lookup').doc(_normalize(oldClockingCardId)).delete();
    await _firestore
        .collection('users')
        .doc(uid)
        .update({'clockingCardId': newClockingCardId.trim()});
  }

  Future<AppUser?> loadCurrentAppUser() async {
    final fbUser = _auth.currentUser;
    if (fbUser == null) return null;
    final doc = await _firestore.collection('users').doc(fbUser.uid).get();
    if (!doc.exists) return null;
    return AppUser.fromMap(fbUser.uid, doc.data()!);
  }
}

enum PasswordResetOutcome { sent, noAccount, noRecoveryEmail }

enum UserRoleInput { admin, technician, operator }

extension on UserRoleInput {
  UserRole toRole() {
    switch (this) {
      case UserRoleInput.admin:
        return UserRole.admin;
      case UserRoleInput.operator:
        return UserRole.operator;
      case UserRoleInput.technician:
        return UserRole.technician;
    }
  }
}
