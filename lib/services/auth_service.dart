import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/app_user.dart';
import '../utils/constants.dart';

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
      throw Exception('Firebase is not initialized. Please configure Firebase.');
    }

    try {
      final credential = await _auth!.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        return await getUserData(credential.user!.uid);
      }
      return null;
    } catch (e) {
      throw Exception('Sign in failed: $e');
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
      throw Exception('Firebase is not initialized. Please configure Firebase.');
    }

    try {
      final credential = await _auth!.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        final appUser = AppUser(
          id: credential.user!.uid,
          email: email,
          name: name,
          phone: phone,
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
    } catch (e) {
      throw Exception('Registration failed: $e');
    }
  }

  Future<AppUser?> getUserData(String userId) async {
    if (_firestore == null) {
      throw Exception('Firebase is not initialized. Please configure Firebase.');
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
    } catch (e) {
      throw Exception('Failed to get user data: $e');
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
      throw Exception('Firebase is not initialized. Please configure Firebase.');
    }

    try {
      await _firestore!
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .update(updates);
    } catch (e) {
      throw Exception('Failed to update profile: $e');
    }
  }
}
