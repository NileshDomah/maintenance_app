enum UserRole { admin, technician, operator }

UserRole userRoleFromString(String value) {
  switch (value) {
    case 'admin':
      return UserRole.admin;
    case 'operator':
      return UserRole.operator;
    case 'technician':
    default:
      return UserRole.technician;
  }
}

String userRoleToString(UserRole role) {
  switch (role) {
    case UserRole.admin:
      return 'admin';
    case UserRole.technician:
      return 'technician';
    case UserRole.operator:
      return 'operator';
  }
}

String userRoleLabel(UserRole role) {
  switch (role) {
    case UserRole.admin:
      return 'Administrator';
    case UserRole.technician:
      return 'Technician';
    case UserRole.operator:
      return 'Operator';
  }
}
