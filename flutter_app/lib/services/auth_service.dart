// ============================================================================
// services/auth_service.dart — Firebase Authentication (Phone & Email fallback)
// ============================================================================

import 'package:firebase_auth/firebase_auth.dart';
import 'firestore_service.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  String? _verificationId;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ── Phone Authentication ──────────────────────────────────────────────────

  /// Starts the phone number verification process.
  Future<void> verifyPhone({
    required String phoneNumber,
    required Function(String verificationId) codeSent,
    required Function(Exception e) verificationFailed,
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (PhoneAuthCredential credential) async {
        // Auto-resolution (mostly Android only)
        await _auth.signInWithCredential(credential);
        await FirestoreService().ensureUserProfile(currentUser!);
      },
      verificationFailed: verificationFailed,
      codeSent: (String verificationId, int? resendToken) {
        _verificationId = verificationId;
        codeSent(verificationId);
      },
      codeAutoRetrievalTimeout: (String verificationId) {
        _verificationId = verificationId;
      },
    );
  }

  /// Verifies the OTP entered by the user.
  Future<UserCredential> verifyOtp(String smsCode) async {
    if (_verificationId == null) throw Exception('Verification ID is null. Request OTP again.');
    
    PhoneAuthCredential credential = PhoneAuthProvider.credential(
      verificationId: _verificationId!,
      smsCode: smsCode,
    );
    
    final userCredential = await _auth.signInWithCredential(credential);
    await FirestoreService().ensureUserProfile(userCredential.user!);
    return userCredential;
  }

  // ── Anonymous Fallback ───────────────────────────────────────────────────
  // Useful if Phone auth is broken during development
  Future<UserCredential> signInAnonymously() async {
    final userCredential = await _auth.signInAnonymously();
    await FirestoreService().ensureUserProfile(userCredential.user!);
    return userCredential;
  }

  // ── General ──────────────────────────────────────────────────────────────

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
