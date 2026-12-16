import 'package:cloud_firestore/cloud_firestore.dart';

/// Administrator user model with enhanced security fields
class AdminUser {
  final String userId;
  final String email;
  final bool emailVerified;
  final AdminStatus status;
  final DateTime createdAt;
  final String? createdBy; // Admin who created this admin
  final DateTime? lastLogin;
  final List<String> permissions;

  AdminUser({
    required this.userId,
    required this.email,
    required this.emailVerified,
    required this.status,
    required this.createdAt,
    this.createdBy,
    this.lastLogin,
    this.permissions = const [],
  });

  factory AdminUser.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return AdminUser(
      userId: doc.id,
      email: data['email'] as String,
      emailVerified: data['emailVerified'] as bool? ?? false,
      status: AdminStatusX.fromValue(data['status'] as String?) ??
          AdminStatus.pendingVerification,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      createdBy: data['createdBy'] as String?,
      lastLogin: data['lastLogin'] != null
          ? (data['lastLogin'] as Timestamp).toDate()
          : null,
      permissions: data['permissions'] != null
          ? List<String>.from(data['permissions'] as List)
          : [],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'emailVerified': emailVerified,
      'status': status.value,
      'createdAt': Timestamp.fromDate(createdAt),
      if (createdBy != null) 'createdBy': createdBy,
      if (lastLogin != null) 'lastLogin': Timestamp.fromDate(lastLogin!),
      'permissions': permissions,
    };
  }
}

/// Administrator account status
enum AdminStatus {
  active,
  suspended,
  pendingVerification,
}

extension AdminStatusX on AdminStatus {
  String get value {
    switch (this) {
      case AdminStatus.active:
        return 'active';
      case AdminStatus.suspended:
        return 'suspended';
      case AdminStatus.pendingVerification:
        return 'pending_verification';
    }
  }

  String get label {
    switch (this) {
      case AdminStatus.active:
        return 'Active';
      case AdminStatus.suspended:
        return 'Suspended';
      case AdminStatus.pendingVerification:
        return 'Pending Verification';
    }
  }

  static AdminStatus? fromValue(String? value) {
    switch (value) {
      case 'active':
        return AdminStatus.active;
      case 'suspended':
        return AdminStatus.suspended;
      case 'pending_verification':
        return AdminStatus.pendingVerification;
      default:
        return null;
    }
  }
}
