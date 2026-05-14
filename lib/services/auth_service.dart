import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import 'firebase_service.dart';

/// Service untuk menangani autentikasi user
class AuthService {
  static final AuthService _instance = AuthService._internal();

  factory AuthService() {
    return _instance;
  }

  AuthService._internal();

  final FirebaseService _firebaseService = FirebaseService();

  /// Getter untuk current user
  User? get currentUser => _firebaseService.auth.currentUser;

  /// Stream untuk monitoring perubahan auth state
  Stream<User?> get authStateChanges =>
      _firebaseService.auth.authStateChanges();

  /// Login dengan email & password
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _firebaseService.auth
          .signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      print('✅ Login successful: ${userCredential.user?.email}');
      return true;
    } on FirebaseAuthException catch (e) {
      print('❌ Login error: ${e.message}');
      rethrow;
    } catch (e) {
      print('❌ Unexpected error during login: $e');
      rethrow;
    }
  }

  /// Register user baru
  Future<bool> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      final userCredential = await _firebaseService.auth
          .createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = userCredential.user;
      if (user != null) {
        // Update display name
        await user.updateDisplayName(displayName);
        await user.reload();

        // Simpan data user ke Firestore
        await _saveUserToFirestore(
          uid: user.uid,
          email: user.email ?? '',
          displayName: displayName,
        );

        print('✅ Registration successful: ${user.email}');
        return true;
      }
      return false;
    } on FirebaseAuthException catch (e) {
      print('❌ Registration error: ${e.message}');
      rethrow;
    } catch (e) {
      print('❌ Unexpected error during registration: $e');
      rethrow;
    }
  }

  /// Logout user
  Future<void> logout() async {
    try {
      await _firebaseService.auth.signOut();
      print('✅ Logout successful');
    } catch (e) {
      print('❌ Logout error: $e');
      rethrow;
    }
  }

  /// Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _firebaseService.auth.sendPasswordResetEmail(
        email: email.trim(),
      );
      print('✅ Password reset email sent to: $email');
    } catch (e) {
      print('❌ Reset password error: $e');
      rethrow;
    }
  }

  /// Get user data dari Firestore
  Future<UserModel?> getUserData(String uid) async {
    try {
      final doc = await _firebaseService.firestore
          .collection('users')
          .doc(uid)
          .get();

      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('❌ Get user data error: $e');
      return null;
    }
  }

  /// Update FCM token di Firestore
  Future<void> updateFcmToken(String uid, String fcmToken) async {
    try {
      await _firebaseService.firestore.collection('users').doc(uid).update({
        'fcmToken': fcmToken,
      });
      print('✅ FCM token updated');
    } catch (e) {
      print('❌ Update FCM token error: $e');
    }
  }

  /// Simpan data user ke Firestore
  Future<void> _saveUserToFirestore({
    required String uid,
    required String email,
    required String displayName,
  }) async {
    try {
      final userModel = UserModel(
        uid: uid,
        email: email,
        displayName: displayName,
        createdAt: DateTime.now(),
      );

      await _firebaseService.firestore
          .collection('users')
          .doc(uid)
          .set(userModel.toMap());
    } catch (e) {
      print('❌ Save user to Firestore error: $e');
    }
  }
}
