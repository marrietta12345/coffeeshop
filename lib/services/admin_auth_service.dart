import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_role.dart';

/// Service for administrator authentication and authorization
class AdminAuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Check if the currently signed-in user is an administrator
  static Future<bool> isAdmin() async {
    final user = _auth.currentUser;
    if (user == null) return false;

    try {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (!doc.exists) return false;

      final role = UserRoleX.fromValue(doc.data()?['role'] as String?);
      return role == UserRole.admin;
    } catch (e) {
      return false;
    }
  }

  /// Check if current user is admin and email is verified
  static Future<bool> isVerifiedAdmin() async {
    final user = _auth.currentUser;
    if (user == null || !user.emailVerified) return false;

    return await isAdmin();
  }

  /// Get the current admin user ID
  static String? getCurrentAdminId() {
    return _auth.currentUser?.uid;
  }

  /// Get the current admin email
  static String? getCurrentAdminEmail() {
    return _auth.currentUser?.email;
  }

  /// Sign in as administrator
  static Future<AdminSignInResult> signInAdmin(
      String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = credential.user;
      if (user == null) {
        return AdminSignInResult.error('Sign in failed unexpectedly.');
      }

      // Check if user is an admin
      final doc = await _firestore
          .collection('users')
          .doc(user.uid)
          .get()
          .timeout(const Duration(seconds: 8));

      if (!doc.exists) {
        await _auth.signOut();
        return AdminSignInResult.error('Account not found.');
      }

      final role = UserRoleX.fromValue(doc.data()?['role'] as String?);
      if (role != UserRole.admin) {
        await _auth.signOut();
        return AdminSignInResult.error(
            'This account does not have administrator privileges.');
      }

      // Check email verification
      if (!user.emailVerified) {
        await _auth.signOut();
        return AdminSignInResult.emailNotVerified(user.email!);
      }

      // Check account status
      final status = doc.data()?['status'] as String?;
      if (status == 'suspended') {
        await _auth.signOut();
        return AdminSignInResult.error(
            'This administrator account has been suspended.');
      }

      // Update last login
      await _firestore.collection('users').doc(user.uid).update({
        'lastLogin': FieldValue.serverTimestamp(),
      });

      // Log successful login
      await _logLoginAttempt(user.uid, user.email!, true, null);

      return AdminSignInResult.success(user.uid);
    } on FirebaseAuthException catch (e) {
      String errorMessage;
      switch (e.code) {
        case 'user-not-found':
          errorMessage = 'No account found with this email address.';
          break;
        case 'wrong-password':
          errorMessage = 'Incorrect password.';
          break;
        case 'invalid-email':
          errorMessage = 'Please enter a valid email address.';
          break;
        case 'user-disabled':
          errorMessage = 'This account has been disabled.';
          break;
        case 'too-many-requests':
          errorMessage =
              'Too many failed login attempts. Please try again later.';
          break;
        default:
          errorMessage = 'Failed to sign in. Please try again.';
      }

      // Log failed login attempt
      if (email.isNotEmpty) {
        await _logLoginAttempt(null, email, false, e.code);
      }

      return AdminSignInResult.error(errorMessage);
    } catch (e) {
      return AdminSignInResult.error(
          'An unexpected error occurred. Please try again.');
    }
  }

  /// Sign out admin
  static Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Log login attempt for security monitoring
  static Future<void> _logLoginAttempt(
    String? userId,
    String email,
    bool success,
    String? errorReason,
  ) async {
    try {
      await _firestore.collection('admin_login_logs').add({
        'userId': userId,
        'email': email,
        'timestamp': FieldValue.serverTimestamp(),
        'success': success,
        'errorReason': errorReason,
        'userAgent': 'Flutter App', // Could be enhanced with actual user agent
      });
    } catch (e) {
      // Silent fail - don't block login if logging fails
      print('Failed to log admin login attempt: $e');
    }
  }

  /// Resend email verification
  static Future<void> resendVerificationEmail() async {
    final user = _auth.currentUser;
    if (user != null && !user.emailVerified) {
      await user.sendEmailVerification();
    }
  }

  /// Check failed login attempts for an email (for account locking)
  static Future<int> getFailedLoginAttempts(String email) async {
    try {
      final now = DateTime.now();
      final oneHourAgo = now.subtract(const Duration(hours: 1));

      final snapshot = await _firestore
          .collection('admin_login_logs')
          .where('email', isEqualTo: email)
          .where('success', isEqualTo: false)
          .where('timestamp', isGreaterThan: Timestamp.fromDate(oneHourAgo))
          .get();

      return snapshot.docs.length;
    } catch (e) {
      return 0;
    }
  }
}

/// Result of admin sign-in attempt
class AdminSignInResult {
  final bool success;
  final String? userId;
  final String? errorMessage;
  final bool emailNotVerified;
  final String? unverifiedEmail;

  AdminSignInResult._({
    required this.success,
    this.userId,
    this.errorMessage,
    this.emailNotVerified = false,
    this.unverifiedEmail,
  });

  factory AdminSignInResult.success(String userId) {
    return AdminSignInResult._(success: true, userId: userId);
  }

  factory AdminSignInResult.error(String errorMessage) {
    return AdminSignInResult._(success: false, errorMessage: errorMessage);
  }

  factory AdminSignInResult.emailNotVerified(String email) {
    return AdminSignInResult._(
      success: false,
      emailNotVerified: true,
      unverifiedEmail: email,
      errorMessage: 'Please verify your email address before signing in.',
    );
  }
}
