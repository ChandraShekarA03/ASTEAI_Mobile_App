enum UserRole { anonymous, buyer, expert, admin }

extension UserRoleLabel on UserRole {
  String get label {
    switch (this) {
      case UserRole.anonymous:
        return 'Visitor';
      case UserRole.buyer:
        return 'Buyer';
      case UserRole.expert:
        return 'Expert';
      case UserRole.admin:
        return 'Admin';
    }
  }
}
