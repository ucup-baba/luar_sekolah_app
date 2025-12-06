import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:luarsekolah_app/features/login/domain/usecases/login_user.dart'; // Import Use Case
import 'package:luarsekolah_app/app_pages.dart';
import 'package:luarsekolah_app/core/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';

class LoginController extends GetxController with WidgetsBindingObserver {
  // 1. Ambil service
  final LoginUserUseCase loginUserUseCase = Get.find(); // (PAKAI INI)

  // 2. Controllers
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // 3. State UI
  final isPasswordVisible = false.obs;
  final isCaptchaChecked = false.obs;
  final isFormValid = false.obs;
  final isGoogleSignInLoading = false.obs;

  // Stream subscription for auth state changes
  StreamSubscription? _authStateSubscription;

  @override
  void onInit() {
    super.onInit();
    // Register lifecycle observer to handle app pause/resume
    WidgetsBinding.instance.addObserver(this);

    // Register callback in AuthService to handle sign-in completion
    // even if app was paused during Google Sign-In
    AuthService().registerSignInCompleteCallback(() {
      debugPrint('LoginController: Sign-in completed callback received');
      // Use post-frame callback to ensure app is ready
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _handleSignInComplete();
      });
    });

    // Listen to Firebase Auth state changes
    // This will automatically trigger when user signs in, even if app was paused
    _authStateSubscription = AuthService().authStateChanges.listen((
      User? user,
    ) {
      if (user != null && isGoogleSignInLoading.value) {
        debugPrint(
          'LoginController: Auth state changed - user authenticated: ${user.uid}',
        );
        // User is authenticated, complete the sign-in process
        // Use post-frame callback to ensure app is ready
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _handleSignInComplete();
        });
      } else if (user == null && isGoogleSignInLoading.value) {
        debugPrint('LoginController: Auth state changed - user signed out');
        // User signed out, reset loading state
        isGoogleSignInLoading.value = false;
      }
    });

    // Tambahkan listener untuk validasi tombol
    emailController.addListener(checkFormValidity);
    passwordController.addListener(checkFormValidity);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    debugPrint('LoginController: App lifecycle changed to: $state');

    // When app resumes, check if Google Sign-In completed
    if (state == AppLifecycleState.resumed) {
      debugPrint('LoginController: App resumed, checking authentication state...');
      // Use post-frame callback to ensure app is fully resumed
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkAuthStateAfterResume();
      });
    } else if (state == AppLifecycleState.paused) {
      debugPrint(
        'LoginController: App paused - sign-in process will continue in background',
      );
    }
  }

  // Check authentication state after app resumes
  Future<void> _checkAuthStateAfterResume() async {
    try {
      final authService = AuthService();
      final currentUser = authService.currentUser;

      if (currentUser != null && isGoogleSignInLoading.value) {
        debugPrint(
          'LoginController: User is authenticated after resume, completing sign-in...',
        );
        await _handleSignInComplete();
      } else if (currentUser == null && isGoogleSignInLoading.value) {
        debugPrint(
          'LoginController: User is not authenticated after resume, resetting loading state...',
        );
        isGoogleSignInLoading.value = false;
      }
    } catch (e) {
      debugPrint('LoginController: Error checking auth state after resume: $e');
      isGoogleSignInLoading.value = false;
    }
  }

  // Handle sign-in completion
  Future<void> _handleSignInComplete() async {
    if (!isGoogleSignInLoading.value) {
      debugPrint('LoginController: Sign-in already completed or not in progress');
      return;
    }

    try {
      debugPrint('LoginController: Handling sign-in completion...');

      // Add delay to ensure context is restored
      await Future.delayed(const Duration(milliseconds: 500));
      await WidgetsBinding.instance.endOfFrame;

      // Navigate to home
      debugPrint('LoginController: Navigating to home...');
      await _navigateToHomeSafely();

      // Don't show snackbar - navigation itself is the success indicator
      // Snackbar can cause overlay issues during navigation
      debugPrint('LoginController: Sign-in completed and navigated to home');
    } catch (e) {
      debugPrint('LoginController: Error handling sign-in completion: $e');
    } finally {
      isGoogleSignInLoading.value = false;
    }
  }

  @override
  void onClose() {
    // Cancel auth state subscription
    _authStateSubscription?.cancel();
    _authStateSubscription = null;

    // Remove lifecycle observer
    WidgetsBinding.instance.removeObserver(this);

    // Clear callbacks
    AuthService().clearSignInCompleteCallbacks();

    // Dispose controllers
    emailController.dispose();
    passwordController.dispose();

    super.onClose();
  }

  // Aksi UI
  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void toggleCaptcha(bool? value) {
    isCaptchaChecked.value = value ?? false;
    checkFormValidity();
  }

  // Validasi Tombol
  void checkFormValidity() {
    final isEmailValid = GetUtils.isEmail(emailController.text);
    final isPasswordValid = passwordController.text.isNotEmpty;
    isFormValid.value =
        isEmailValid && isPasswordValid && isCaptchaChecked.value;
  }

  // Navigasi
  void goToRegister() {
    // Pindah ke halaman register (ganti, jangan tumpuk)
    Get.offNamed('/register');
  }

  void forgotPassword() {
    Get.snackbar(
      'Fitur',
      'Halaman Lupa Password belum dibuat.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  // Aksi Google Sign-In
  void loginWithGoogle() async {
    if (isGoogleSignInLoading.value) return; // Prevent multiple calls

    try {
      isGoogleSignInLoading.value = true;
      debugPrint('LoginController: Starting Google Sign-In process...');

      // Panggil Use Case untuk Google Sign-In
      // This will trigger Google Sign-In dialog and may pause the app
      debugPrint('Calling loginUserUseCase.loginWithGoogle()...');
      await loginUserUseCase.loginWithGoogle();
      debugPrint('loginUserUseCase.loginWithGoogle() completed');

      // Note: If app was paused, the auth state listener or callback will handle completion
      // But we also try to complete here in case app didn't pause
      debugPrint('Google Sign-In berhasil, mempersiapkan navigasi...');

      // Add delay to ensure context is restored after native Google Sign-In
      await Future.delayed(const Duration(milliseconds: 500));

      // Ensure widgets are properly mounted
      await WidgetsBinding.instance.endOfFrame;

      // Check if we're still in loading state (might have been handled by listener/callback)
      if (isGoogleSignInLoading.value) {
        // Navigate immediately after successful login
        debugPrint('Navigating to home...');
        await _navigateToHomeSafely();

        // Don't show snackbar - navigation itself is the success indicator
        debugPrint('LoginController: Sign-in completed and navigated to home');
      } else {
        debugPrint('LoginController: Sign-in already handled by listener/callback');
      }
    } catch (e, stackTrace) {
      // Log full error with stack trace for debugging
      debugPrint('Google Sign-In error: $e');
      debugPrint('Stack trace: $stackTrace');

      // Handle user cancellation - don't show error message
      if (e.toString().contains('dibatalkan') ||
          e.toString().contains('cancelled')) {
        debugPrint('User cancelled Google Sign-In');
        // Just reset loading state, no error message needed
        return;
      }

      // Handle overlay errors gracefully
      if (e.toString().contains('No Overlay widget found') ||
          e.toString().contains('overlay') ||
          e.toString().contains('_Theater')) {
        // If overlay error occurs, just navigate without showing snackbar
        debugPrint('Overlay error during Google Sign-In, navigating directly');
        try {
          await _navigateToHomeSafely();
        } catch (navError) {
          debugPrint('Navigation failed: $navError');
        }
        return;
      }

      // Try to show error message safely for other errors
      try {
        await _showErrorMessageSafely(e);
      } catch (showErrorError) {
        debugPrint('Failed to show error message: $showErrorError');
        // At least log the original error
        debugPrint('Original error was: $e');
      }
    } finally {
      // Always reset loading state
      try {
        isGoogleSignInLoading.value = false;
      } catch (e) {
        debugPrint('Error resetting loading state: $e');
      }
    }
  }

  // Helper method to show error message safely
  Future<void> _showErrorMessageSafely(dynamic error) async {
    try {
      String errorMessage = 'Gagal login dengan Google.';
      if (error is Exception) {
        errorMessage = error.toString().replaceAll('Exception: ', '');
      } else if (error is String) {
        errorMessage = error;
      } else {
        errorMessage = error.toString();
      }

      // Limit error message length
      if (errorMessage.length > 200) {
        errorMessage = '${errorMessage.substring(0, 200)}...';
      }

      // Multiple attempts to show snackbar
      for (int i = 0; i < 3; i++) {
        try {
          // Wait a bit before each attempt
          if (i > 0) {
            await Future.delayed(const Duration(milliseconds: 200));
          }

          final context = Get.context;
          final overlayContext = Get.overlayContext;

          if (context != null && overlayContext != null) {
            try {
              Get.snackbar(
                "Login Gagal",
                errorMessage,
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.red,
                colorText: Colors.white,
                margin: EdgeInsets.all(12),
                duration: const Duration(seconds: 4),
              );
              return; // Success, exit
            } catch (snackbarError) {
              debugPrint('Snackbar attempt $i failed: $snackbarError');
            }
          }
        } catch (e) {
          debugPrint('Snackbar attempt $i error: $e');
        }
      }

      // If all attempts failed, at least log the error
      debugPrint('Could not show error snackbar. Error: $errorMessage');
    } catch (e, stackTrace) {
      debugPrint('Exception in _showErrorMessageSafely: $e');
      debugPrint('Stack trace: $stackTrace');
      debugPrint('Original error: $error');
      // Don't rethrow, just log
    }
  }

  // Helper method to navigate to home safely
  Future<void> _navigateToHomeSafely() async {
    try {
      debugPrint('Attempting navigation to home...');

      // Try GetX navigation first (preferred)
      try {
        final context = Get.context;
        if (context != null) {
          debugPrint('Using GetX navigation...');
          Get.offAllNamed(AppRoutes.home);
          debugPrint('Navigation successful via GetX');
          return;
        }
      } catch (getError) {
        debugPrint('GetX navigation failed: $getError');
      }

      // Fallback to Navigator
      try {
        final context = Get.context;
        if (context != null && context.mounted) {
          debugPrint('Using Navigator fallback...');
          Navigator.of(
            context,
          ).pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
          debugPrint('Navigation successful via Navigator');
          return;
        }
      } catch (navError) {
        debugPrint('Navigator fallback failed: $navError');
      }

      // Last resort: try with delay
      await Future.delayed(const Duration(milliseconds: 500));
      try {
        final context = Get.context;
        if (context != null) {
          Get.offAllNamed(AppRoutes.home);
          debugPrint('Navigation successful after delay');
          return;
        }
      } catch (e) {
        debugPrint('Final navigation attempt failed: $e');
      }

      debugPrint('All navigation attempts failed');
    } catch (e, stackTrace) {
      debugPrint('Exception in _navigateToHomeSafely: $e');
      debugPrint('Stack trace: $stackTrace');
      // Don't rethrow, just log the error
    }
  }

  // Aksi Utama: Login
  void login() async {
    if (!isFormValid.value) return;

    try {
      Get.dialog(
        Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      // 2. Panggil Use Case
      await loginUserUseCase(
        email: emailController.text,
        password: passwordController.text,
      );

      if (Get.isDialogOpen ?? false) Get.back();

      // 3. Navigasi ke Home (Pastikan route home sudah benar di AppPages)
      Get.offAllNamed(AppRoutes.home);
    } catch (e) {
      if (Get.isDialogOpen ?? false) Get.back();

      Get.snackbar(
        "Login Gagal",
        e.toString().replaceAll('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        margin: EdgeInsets.all(12),
      );
    }
  }
}
