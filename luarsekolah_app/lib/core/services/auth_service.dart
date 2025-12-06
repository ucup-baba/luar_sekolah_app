import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class AuthService {
  // Singleton pattern for shared instances
  static final AuthService _instance = AuthService._internal();

  factory AuthService() => _instance;

  AuthService._internal();

  // Store completion callbacks to handle app lifecycle changes
  final List<Function()> _onSignInCompleteCallbacks = [];
  
  /// Register a callback to be called when Google Sign-In completes
  void registerSignInCompleteCallback(Function() callback) {
    _onSignInCompleteCallbacks.add(callback);
  }
  
  /// Clear all callbacks
  void clearSignInCompleteCallbacks() {
    _onSignInCompleteCallbacks.clear();
  }
  
  /// Notify all callbacks that sign-in completed
  void _notifySignInComplete() {
    for (var callback in _onSignInCompleteCallbacks) {
      try {
        callback();
      } catch (e) {
        debugPrint('Error in sign-in complete callback: $e');
      }
    }
    _onSignInCompleteCallbacks.clear();
  }

  // Shared Firebase and Google Sign-In instances
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  // Configure GoogleSignIn
  // For Android, the plugin will automatically use OAuth client from google-services.json
  // We only need serverClientId (Web Client ID) for getting ID token for Firebase Auth
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
    // Web Client ID (client_type: 3) is required for Firebase Auth to get ID token
    // This allows server-side verification with Firebase
    serverClientId: '739756010873-kjfhvs7c7r4uff4bdl50jmgq4s0l32n6.apps.googleusercontent.com',
    // Force account picker
    forceCodeForRefreshToken: false,
  );

  // Timeout duration for authentication operations
  // Increased timeout for Google Sign-In as it may take longer on some devices
  static const Duration _authTimeout = Duration(seconds: 60);

  /// Sign in with email and password
  Future<void> signInWithEmailAndPassword(String email, String password) async {
    await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    ).timeout(_authTimeout);
  }

  /// Sign in with Google
  Future<void> signInWithGoogle() async {
    try {
      // Check if user is already signed in
      if (await _googleSignIn.isSignedIn()) {
        await _googleSignIn.signOut();
      }

      debugPrint('Starting Google Sign-In flow...');
      debugPrint('GoogleSignIn configuration:');
      debugPrint('  - Scopes: ${_googleSignIn.scopes}');
      debugPrint('  - ServerClientId: ${_googleSignIn.serverClientId}');
      
      // Trigger the authentication flow
      // Note: We don't timeout the signIn() call itself as user needs time to interact
      // The timeout will be handled at the Firebase credential level
      debugPrint('Calling _googleSignIn.signIn()...');
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      debugPrint('Google Sign-In dialog closed. Result: ${googleUser != null ? "Account selected" : "Cancelled"}');

      if (googleUser == null) {
        // User cancelled the sign-in, this is not an error - just return silently
        debugPrint('Google Sign-In cancelled by user');
        throw Exception('Google Sign-In dibatalkan.');
      }

      debugPrint('Google account selected, obtaining authentication details...');
      
      // Obtain the auth details from the request with timeout
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication.timeout(
        _authTimeout,
        onTimeout: () {
          debugPrint('Timeout while obtaining Google authentication details');
          throw TimeoutException('Waktu login habis saat mendapatkan token. Silakan coba lagi.', _authTimeout);
        },
      );

      // Validate that we have the required tokens
      if (googleAuth.idToken == null) {
        debugPrint('ID Token is null, this might indicate a configuration issue.');
        throw Exception('ID Token tidak tersedia. Pastikan:\n1. OAuth client sudah dikonfigurasi di Firebase Console\n2. SHA-1 fingerprint sudah terdaftar\n3. Google Sign-In method sudah di-enable di Firebase Authentication');
      }

      debugPrint('Creating Firebase credential...');
      
      // Create a new credential
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      debugPrint('Signing in with Firebase...');
      
      // Sign in with Firebase using the credential with timeout
      final UserCredential userCredential = await _firebaseAuth.signInWithCredential(credential).timeout(
        _authTimeout,
        onTimeout: () {
          debugPrint('Timeout while signing in with Firebase');
          throw TimeoutException('Waktu login habis saat menghubungkan ke Firebase. Silakan coba lagi.', _authTimeout);
        },
      );
      
      debugPrint('Firebase sign-in completed');
      debugPrint('User ID: ${userCredential.user?.uid}');
      debugPrint('User Email: ${userCredential.user?.email}');
      debugPrint('User Display Name: ${userCredential.user?.displayName}');
      debugPrint('Google Sign-In completed successfully');
      
      // Verify user is actually signed in
      final currentUser = _firebaseAuth.currentUser;
      if (currentUser == null) {
        debugPrint('WARNING: Firebase sign-in completed but currentUser is null!');
        throw Exception('Gagal mendapatkan informasi pengguna setelah login.');
      }
      debugPrint('Verified: Current user is ${currentUser.uid}');
      
      // Notify callbacks that sign-in completed
      // This helps handle cases where app was paused during Google Sign-In
      _notifySignInComplete();
    } on TimeoutException catch (e) {
      debugPrint('Timeout during Google Sign-In: $e');
      await _googleSignIn.signOut();
      throw Exception('Waktu login habis. Silakan coba lagi.');
    } on PlatformException catch (e) {
      // Handle platform-specific errors
      debugPrint('PlatformException during Google Sign-In: ${e.code} - ${e.message}');
      String errorMessage = 'Gagal login dengan Google.';
      
      if (e.code == 'sign_in_failed') {
        if (e.message?.contains('10') == true || 
            e.message?.contains('DEVELOPER_ERROR') == true ||
            e.message?.contains('ApiException: 10') == true) {
          errorMessage = 'Error konfigurasi Google Sign-In.\n\nPastikan:\n1. SHA-1 fingerprint sudah ditambahkan di Firebase Console\n2. google-services.json sudah di-download ulang setelah menambahkan SHA-1\n3. Google Sign-In method sudah di-enable di Firebase Authentication\n4. Aplikasi sudah di-uninstall dan di-install ulang';
        } else {
          errorMessage = 'Google Sign-In gagal: ${e.message ?? "Unknown error"}';
        }
      } else {
        errorMessage = 'Error: ${e.message ?? e.toString()}';
      }
      
      // Clean up on error
      await _googleSignIn.signOut();
      throw Exception(errorMessage);
    } catch (e) {
      debugPrint('Exception during Google Sign-In: $e');
      // Clean up on error
      await _googleSignIn.signOut();
      
      // Provide more helpful error messages
      final errorString = e.toString();
      if (errorString.contains('DEVELOPER_ERROR') || 
          errorString.contains('10') ||
          errorString.contains('ApiException: 10')) {
        throw Exception('Error konfigurasi Google Sign-In.\n\nLangkah perbaikan:\n1. Pastikan SHA-1 fingerprint sudah ditambahkan di Firebase Console\n2. Download ulang google-services.json dari Firebase Console\n3. Replace file android/app/google-services.json\n4. Pastikan Google Sign-In method sudah di-enable di Firebase Authentication\n5. Uninstall dan install ulang aplikasi');
      }
      
      rethrow;
    }
  }

  /// Sign up with email and password
  Future<UserCredential> createUserWithEmailAndPassword(String email, String password) async {
    return await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    ).timeout(_authTimeout);
  }

  /// Sign out from both Firebase and Google
  Future<void> signOut() async {
    await Future.wait([
      _firebaseAuth.signOut(),
      _googleSignIn.signOut(),
    ]);
  }

  /// Get current user
  User? get currentUser => _firebaseAuth.currentUser;

  /// Stream of authentication state changes
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();
}
