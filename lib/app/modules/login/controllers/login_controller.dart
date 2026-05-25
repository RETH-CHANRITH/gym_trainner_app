import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gym_trainer/app/utils/app_scaffold_messenger.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../routes/app_pages.dart';
import '../../../services/user_role_service.dart';

class LoginController extends ChangeNotifier {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool isLoading = false;
  bool isGoogleLoading = false;
  int _wrongPasswordCount = 0;

  final _auth = FirebaseAuth.instance;
  final _googleSignIn = GoogleSignIn();

  final UserRoleService _roleService;

  // Accept UserRoleService via constructor (injected by providers)
  LoginController(this._roleService) {
    // Pre-fill email if passed from sign-up screen
    final ctx = appNavigatorKey.currentContext;
    final args = ctx != null ? ModalRoute.of(ctx)?.settings.arguments as Map<String, dynamic>? : null;
    if (args != null && args['email'] != null) {
      emailController.text = args['email'];
    }
  }

  Future<void> signInWithGoogle() async {
    isGoogleLoading = true;
    notifyListeners();
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        showAppSnackBar(
            'Cancelled',
            'Google sign-in was cancelled.',
            top: true,
          );
        return;
      }

      final googleAuth = await googleUser.authentication;

      if (googleAuth.idToken == null || googleAuth.idToken!.isEmpty) {
        showAppSnackBar(
          'Google sign-in failed',
          'Missing Google ID token. This is usually a Firebase/Google config issue (Google provider not enabled, SHA fingerprints, or device Google Play Services).',
          backgroundColor: const Color(0xFFFF5C5C),
          textColor: Colors.white,
          duration: const Duration(seconds: 6),
          top: true,
        );
        return;
      }

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final result = await _auth.signInWithCredential(credential);
      if (result.user == null) {
        showAppSnackBar(
          'Sign-in failed',
          'Google authentication returned no user. Please try again.',
          backgroundColor: const Color(0xFFFF5C5C),
          textColor: Colors.white,
          top: true,
        );
        return;
      }

      await _redirectByRole(result.user);
    } on FirebaseAuthException catch (e) {
      String message = e.message ?? 'Google sign-in failed.';
      if (e.code == 'network-request-failed') {
        message =
            'Network error while contacting Firebase. On emulator this is often DNS/proxy/VPN related — try opening https://accounts.google.com in the emulator browser, disable any VPN/proxy, and restart the emulator.';
      } else if (e.code == 'operation-not-allowed') {
        message =
            'Google sign-in is disabled in Firebase Auth. Enable it in Firebase Console → Authentication → Sign-in method → Google.';
      } else if (e.code == 'account-exists-with-different-credential') {
        message =
            'This email is linked with another sign-in method. Use that method first.';
      } else if (e.code == 'invalid-credential') {
        message =
            'Invalid Google credential. Verify Firebase project config and SHA fingerprints.';
      }
      showAppSnackBar(
        'Error',
        '$message (code: ${e.code})',
        backgroundColor: const Color(0xFFFF5C5C),
        textColor: Colors.white,
        top: true,
      );
    } on PlatformException catch (e) {
      final details = '${e.code}${e.message != null ? ': ${e.message}' : ''}';

      // Common GoogleSignIn plugin codes:
      // - sign_in_canceled
      // - sign_in_failed (often contains ApiException: 10 developer_error / SHA1 mismatch)
      // - network_error
      // - sign_in_required
      final hint = switch (e.code) {
        'network_error' =>
          'This is almost always a device/emulator network/DNS issue. If IP works but hosts fail ("unknown host"), fix DNS/proxy/VPN and restart the emulator. Also ensure the emulator image includes Google Play services.',
        'sign_in_canceled' => 'You cancelled the Google account chooser.',
        'sign_in_failed' =>
          'If you see ApiException: 10, this is a SHA-1/OAuth client mismatch or missing Google Play Services.',
        _ => null,
      };

      showAppSnackBar(
        'Google Sign-In error',
        hint == null
            ? 'Platform error: $details'
            : 'Platform error: $details\n$hint',
        backgroundColor: const Color(0xFFFF5C5C),
        textColor: Colors.white,
        duration: const Duration(seconds: 7),
        top: true,
      );
    } catch (e) {
      showAppSnackBar(
        'Error',
        'Google sign-in failed: $e',
        backgroundColor: const Color(0xFFFF5C5C),
        textColor: Colors.white,
        duration: const Duration(seconds: 4),
        top: true,
      );
    } finally {
      isGoogleLoading = false;
      notifyListeners();
    }
  }

  Future<void> login() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      showAppSnackBar(
        'Error',
        'Please fill in all fields',
        backgroundColor: const Color(0xFFFF5C5C),
        textColor: Colors.white,
        top: true,
      );
      return;
    }

    isLoading = true;
    notifyListeners();
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      _wrongPasswordCount = 0;
      await _redirectByRole(result.user);
    } on FirebaseAuthException catch (e) {
      _wrongPasswordCount++;

      if (_wrongPasswordCount >= 3) {
        _wrongPasswordCount = 0;
        showAppSnackBar(
          'Too many failed attempts',
          'Redirecting you to create a new account...',
          backgroundColor: const Color(0xFFFF5C5C),
          textColor: Colors.white,
          duration: const Duration(seconds: 2),
          top: true,
        );
        await Future.delayed(const Duration(seconds: 2));
        navigateToNamedAndRemoveAll(Routes.SIGN_UP);
        return;
      }

      String message = 'Login failed. Please try again.';
      if (e.code == 'user-not-found')
        message = 'No account found with this email.';
      if (e.code == 'wrong-password' || e.code == 'invalid-credential')
        message = 'Incorrect password.';
      if (e.code == 'invalid-email') message = 'Invalid email address.';

      final remaining = 3 - _wrongPasswordCount;
      showAppSnackBar(
        'Error',
        '$message $remaining attempt(s) left.',
        backgroundColor: const Color(0xFFFF5C5C),
        textColor: Colors.white,
        top: true,
      );
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> forgotPassword() async {
    final email = emailController.text.trim();
    if (email.isEmpty) {
      showAppSnackBar(
        'Error',
        'Enter your email first',
        backgroundColor: const Color(0xFFFF5C5C),
        textColor: Colors.white,
        top: true,
      );
      return;
    }
    try {
      await _auth.sendPasswordResetEmail(email: email);
      showAppSnackBar(
        'Sent',
        'Password reset email sent',
        backgroundColor: const Color(0xFFCBFF47),
        textColor: const Color(0xFF0A0A0F),
        top: true,
      );
    } on FirebaseAuthException catch (e) {
      showAppSnackBar(
        'Error',
        e.message ?? 'Failed to send reset email',
        backgroundColor: const Color(0xFFFF5C5C),
        textColor: Colors.white,
        top: true,
      );
    }
  }

  Future<void> _redirectByRole(User? user) async {
    if (user == null) {
      navigateToNamedAndRemoveAll(Routes.HOME);
      return;
    }

    try {
      final role = await _roleService.ensureAndGetRole(user);
      switch (role) {
        case 'trainer':
          navigateToNamedAndRemoveAll(Routes.TRAINER_DASHBOARD);
          break;
        case 'admin':
          navigateToNamedAndRemoveAll(Routes.ADMIN_DASHBOARD);
          break;
        default:
          navigateToNamedAndRemoveAll(Routes.HOME);
      }
    } catch (_) {
      navigateToNamedAndRemoveAll(Routes.HOME);
    }
  }

  @override
  void dispose() {
    // Avoid disposing text controllers here because this page can be replaced
    // during transition animations, causing TextField to read a disposed
    // controller for one frame.
    super.dispose();
  }
}
