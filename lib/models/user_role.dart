/// The three account types in Kafelo. Stored in Firestore under
/// `users/{uid}` so sign-in can verify a person is using the login page
/// that matches how their account was actually created.
enum UserRole { customer, owner, admin }

extension UserRoleX on UserRole {
  /// The exact string stored in Firestore for this role.
  String get value {
    switch (this) {
      case UserRole.customer:
        return 'customer';
      case UserRole.owner:
        return 'owner';
      case UserRole.admin:
        return 'admin';
    }
  }

  /// Human-readable name shown in error messages / UI.
  String get label {
    switch (this) {
      case UserRole.customer:
        return 'Coffee Explorer';
      case UserRole.owner:
        return 'Coffee Shop Owner';
      case UserRole.admin:
        return 'Administrator';
    }
  }

  static UserRole? fromValue(String? value) {
    switch (value) {
      case 'customer':
        return UserRole.customer;
      case 'owner':
        return UserRole.owner;
      case 'admin':
        return UserRole.admin;
      default:
        return null;
    }
  }
}

/// Firestore collection where each user's role/profile document lives.
const String usersCollection = 'users';




