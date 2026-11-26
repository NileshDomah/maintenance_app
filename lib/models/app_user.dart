import 'user_role.dart';

class AppUser {
  final String uid;
  final String clockingCardId;
  final String name;
  final UserRole role;
  final bool active;

  const AppUser({
    required this.uid,
    required this.clockingCardId,
    required this.name,
    required this.role,
    this.active = true,
  });

  bool get isAdmin => role == UserRole.admin;
  bool get isTechnician => role == UserRole.technician;
  bool get isOperator => role == UserRole.operator;

  factory AppUser.fromMap(String uid, Map<String, dynamic> map) {
    return AppUser(
      uid: uid,
      clockingCardId: map['clockingCardId'] as String,
      name: map['name'] as String,
      role: userRoleFromString(map['role'] as String),
      active: map['active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'clockingCardId': clockingCardId,
      'name': name,
      'role': userRoleToString(role),
      'active': active,
    };
  }
}
