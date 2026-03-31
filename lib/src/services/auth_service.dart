import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';
import '../models.dart';
import 'network_service.dart';

class AuthService {
  AuthService._internal();
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final NetworkService _network = NetworkService();

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  bool get isLoggedIn => _auth.currentUser != null;

  // ── Sign In ───────────────────────────────────────────────────────────────
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseError(e);
    }
  }

  // ── Sign Up ───────────────────────────────────────────────────────────────
  Future<void> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      await credential.user?.updateDisplayName(name.trim());
      await credential.user?.reload();
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseError(e);
    }
  }

  // ── Fetch Profile ─────────────────────────────────────────────────────────
  Future<AppUserProfile?> fetchMe() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    try {
      final token = await user.getIdToken(true);
      final data = await _network.getJson(
        ApiConfig.authMe,
        headers: {'Authorization': 'Bearer $token'},
      );

      if (data['success'] == true && data['user'] != null) {
        return AppUserProfile.fromJson(data['user'] as Map<String, dynamic>);
      }

      // Fallback: build profile from Firebase user
      return _profileFromFirebaseUser(user);
    } catch (_) {
      // If backend unavailable, still return Firebase user data
      return _profileFromFirebaseUser(user);
    }
  }

  AppUserProfile _profileFromFirebaseUser(User user) {
    return AppUserProfile(
      uid: user.uid,
      email: user.email ?? '',
      name: user.displayName ?? 'Student',
      avatarUrl: user.photoURL,
      raw: {
        'uid': user.uid,
        'email': user.email ?? '',
        'name': user.displayName ?? 'Student',
        'photoURL': user.photoURL,
      },
    );
  }

  // ── Get Auth Token ────────────────────────────────────────────────────────
  Future<String?> getIdToken({bool forceRefresh = false}) async {
    return _auth.currentUser?.getIdToken(forceRefresh);
  }

  // ── Send Password Reset ───────────────────────────────────────────────────
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseError(e);
    }
  }

  // ── Sign Out ──────────────────────────────────────────────────────────────
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      // Clear any cached user data
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('cached_profile');
    } catch (e) {
      throw Exception('Sign out failed: $e');
    }
  }

  // ── Map Firebase Errors ───────────────────────────────────────────────────
  Exception _mapFirebaseError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return Exception('No account found with this email.');
      case 'wrong-password':
        return Exception('Incorrect password. Please try again.');
      case 'invalid-credential':
        return Exception('Invalid email or password.');
      case 'email-already-in-use':
        return Exception('An account with this email already exists.');
      case 'weak-password':
        return Exception('Password is too weak. Use at least 8 characters.');
      case 'invalid-email':
        return Exception('Please enter a valid email address.');
      case 'too-many-requests':
        return Exception('Too many attempts. Please wait a moment and try again.');
      case 'network-request-failed':
        return Exception('Network error. Please check your internet connection.');
      case 'user-disabled':
        return Exception('This account has been disabled. Contact support.');
      default:
        return Exception(e.message ?? 'Authentication failed. Please try again.');
    }
  }
}
