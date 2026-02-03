import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/app_user.dart';
import '../core/constants/app_constants.dart';
import '../core/validators/app_validators.dart';
import '../core/exceptions/app_exceptions.dart';

class AuthService {
  FirebaseAuth? _auth;
  FirebaseFirestore? _firestore;

  bool get isFirebaseAvailable {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  AuthService() {
    if (isFirebaseAvailable) {
      try {
        _auth = FirebaseAuth.instance;
        _firestore = FirebaseFirestore.instance;
      } catch (e) {
        _auth = null;
        _firestore = null;
      }
    }
  }

  User? get currentUser => _auth?.currentUser;

  Stream<User?> get authStateChanges {
    if (_auth == null) {
      return const Stream.empty();
    }
    return _auth!.authStateChanges();
  }

  Future<AppUser?> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    if (_auth == null || _firestore == null) {
      throw AppFirebaseException(AppConstants.firebaseNotInitialized);
    }

    // Validate input
    final emailValidation = AppValidators.validateEmail(email);
    if (emailValidation != null) {
      throw ValidationException('email', emailValidation);
    }

    try {
      final credential = await _auth!.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (credential.user != null) {
        return await getUserData(credential.user!.uid);
      }
      return null;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_getAuthErrorMessage(e.code));
    } catch (e) {
      throw AuthException('Sign in failed: ${e.toString()}');
    }
  }

  Future<AppUser?> registerWithEmailAndPassword(
    String email,
    String password,
    String name,
    String phone,
    UserRole role,
  ) async {
    if (_auth == null || _firestore == null) {
      throw AppFirebaseException(AppConstants.firebaseNotInitialized);
    }

    // Validate all inputs
    final emailValidation = AppValidators.validateEmail(email);
    if (emailValidation != null) {
      throw ValidationException('email', emailValidation);
    }

    final passwordValidation = AppValidators.validatePassword(password);
    if (passwordValidation != null) {
      throw ValidationException('password', passwordValidation);
    }

    final nameValidation = AppValidators.validateName(name);
    if (nameValidation != null) {
      throw ValidationException('name', nameValidation);
    }

    final phoneValidation = AppValidators.validatePhone(phone);
    if (phoneValidation != null) {
      throw ValidationException('phone', phoneValidation);
    }

    try {
      final credential = await _auth!.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (credential.user != null) {
        final appUser = AppUser(
          id: credential.user!.uid,
          email: email.trim(),
          name: name.trim(),
          phone: phone.replaceAll(RegExp(r'[^\d+]'), ''),
          role: role,
          createdAt: DateTime.now(),
        );

        await _firestore!
            .collection(AppConstants.usersCollection)
            .doc(credential.user!.uid)
            .set(appUser.toMap());

        return appUser;
      }
      return null;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_getAuthErrorMessage(e.code));
    } catch (e) {
      throw AuthException('Registration failed: ${e.toString()}');
    }
  }

  Future<AppUser?> getUserData(String userId) async {
    if (_firestore == null) {
      throw AppFirebaseException(AppConstants.firebaseNotInitialized);
    }

    try {
      final doc = await _firestore!
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .get();

      if (doc.exists) {
        return AppUser.fromMap(doc.data()!);
      }
      return null;
    } on AppException catch (e) {
      rethrow;
    } catch (e) {
      throw AppFirebaseException('Failed to get user data: ${e.toString()}');
    }
  }

  Future<void> signOut() async {
    if (_auth == null) {
      return;
    }
    await _auth!.signOut();
  }

  Future<void> updateUserProfile(String userId, Map<String, dynamic> updates) async {
    if (_firestore == null) {
      throw AppFirebaseException(AppConstants.firebaseNotInitialized);
    }

    try {
      await _firestore!
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .update(updates);
    } on AppException catch (e) {
      rethrow;
    } catch (e) {
      throw AppFirebaseException('Failed to update profile: ${e.toString()}');
    }
  }

  /// Helper method to convert Firebase Auth error codes to user-friendly messages
  String _getAuthErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'User not found. Please check your email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-email':
        return 'Invalid email format.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'too-many-requests':
        return 'Too many login attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'Operation not allowed. Please try again.';
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'weak-password':
        return 'Password is too weak. Please choose a stronger password.';
      case 'invalid-credential':
        return 'Invalid credentials. Please try again.';
      default:
        return 'Authentication error: $code';
    }
  }
}
