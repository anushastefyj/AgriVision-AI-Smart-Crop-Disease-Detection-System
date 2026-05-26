// ============================================================================
// providers/auth_provider.dart — State management for Firebase Auth
// ============================================================================

import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

enum AuthState { initial, authenticated, unauthenticated, loading, error }

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  AuthState _state = AuthState.initial;
  User? _user;
  UserProfile? _profile;
  String _errorMessage = '';

  AuthState get state => _state;
  User? get user => _user;
  UserProfile? get profile => _profile;
  String get errorMessage => _errorMessage;

  AuthProvider() {
    _init();
  }

  void _init() {
    _authService.authStateChanges.listen((User? user) async {
      _user = user;
      if (user != null) {
        await _loadProfile(user.uid);
        _state = AuthState.authenticated;
      } else {
        _profile = null;
        _state = AuthState.unauthenticated;
      }
      notifyListeners();
    });
  }

  Future<void> _loadProfile(String uid) async {
    try {
      _profile = await _firestoreService.getUserProfile(uid);
    } catch (e) {
      print('Error loading profile: $e');
    }
  }

  // Set loading state safely
  void _setLoading() {
    _state = AuthState.loading;
    _errorMessage = '';
    notifyListeners();
  }

  void _setError(String message) {
    _state = AuthState.error;
    _errorMessage = message;
    notifyListeners();
  }

  // ── Phone Auth ──────────────────────────────────────────────────────────

  Future<void> startPhoneAuth(String phone, {
    required Function(String) onCodeSent,
    required Function(String) onError,
  }) async {
    _setLoading();
    
    try {
      await _authService.verifyPhone(
        phoneNumber: phone,
        codeSent: (verificationId) {
          _state = AuthState.unauthenticated; // Revert loading, wait for OTP
          notifyListeners();
          onCodeSent(verificationId);
        },
        verificationFailed: (error) {
          _setError(error.message ?? 'Phone verification failed');
          onError(error.message ?? 'Phone verification failed');
        },
      );
    } catch (e) {
      _setError(e.toString());
      onError(e.toString());
    }
  }

  Future<void> verifyOtp(String smsCode) async {
    _setLoading();
    try {
      await _authService.verifyOtp(smsCode);
      // The authStateChanges stream will handle setting state to authenticated
    } catch (e) {
      _setError('Invalid OTP. Please try again.');
      throw Exception('OTP verification failed');
    }
  }

  // ── Fallback Auth ───────────────────────────────────────────────────────

  Future<void> signInAnonymously() async {
    _setLoading();
    try {
      await _authService.signInAnonymously();
    } catch (e) {
      _setError(e.toString());
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
  }
}
