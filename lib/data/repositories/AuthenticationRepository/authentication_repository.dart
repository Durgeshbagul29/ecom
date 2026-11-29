import 'package:ecom/bindings/general_bindings.dart';
import 'package:ecom/data/repositories/user/user_repository.dart';
import 'package:ecom/features/personalization/controllers/user_controller.dart';
import 'package:ecom/navigation_menu.dart';
import 'package:ecom/routes/app_routes.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthenticationRepository extends GetxController {
  static AuthenticationRepository get instance => Get.find();

  FirebaseAuth? get _authOrNull =>
      Firebase.apps.isNotEmpty ? FirebaseAuth.instance : null;
  FirebaseAuth get _auth => FirebaseAuth.instance;

  // Variables
  final deviceStorage = GetStorage();
  bool _initialRedirectTriggered = false;
  bool _isRedirecting = false;

  /// Get Authenticated User Data - (Getter Method)
  User? get authUser => _authOrNull?.currentUser;

  @override
  void onReady() {
    super.onReady();
    // Only redirect here if GetMaterialApp and core bindings are already mounted.
    if (Get.key.currentState?.mounted == true &&
        Get.isRegistered<UserRepository>()) {
      handleInitialRedirect();
    }
  }

  /// Idempotent startup redirect invoked once GetMaterialApp & GeneralBindings are ready.
  Future<void> handleInitialRedirect() async {
    if (_initialRedirectTriggered) return;
    _initialRedirectTriggered = true;
    await screenRedirect();
  }

  /// Function to show relevant screen without duplicate or premature navigation.
  Future<void> screenRedirect() async {
    if (_isRedirecting) return;

    final navigatorState = Get.key.currentState;
    if (navigatorState == null || !navigatorState.mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        screenRedirect();
      });
      return;
    }

    // Ensure core bindings exist even if triggered outside GetMaterialApp.
    if (!Get.isRegistered<UserRepository>()) {
      GeneralBindings().dependencies();
    }

    _isRedirecting = true;
    try {
      final User? user = authUser;
      if (user != null) {
        if (user.emailVerified) {
          if (Get.currentRoute == AppRoutes.navigationMenu) return;
          Get.offAllNamed(AppRoutes.navigationMenu);
        } else {
          if (Get.currentRoute == AppRoutes.verifyEmail) return;
          Get.offAllNamed(AppRoutes.verifyEmail, arguments: user.email);
        }
      } else {
        /// Local Storage check first time or not
        deviceStorage.writeIfNull('isFirstTime', true);
        final targetRoute = deviceStorage.read('isFirstTime') != true
            ? AppRoutes.login
            : AppRoutes.onboarding;
        if (Get.currentRoute == targetRoute) return;
        Get.offAllNamed(targetRoute);
      }
    } finally {
      _isRedirecting = false;
    }
  }

  //* ------------------- Email and Password Sign-In ------------------- */

  /// [EmailAuthentication] - SignIn
  Future<UserCredential> loginWithEmailAndPassword(String email, String password) async {
    if (kDebugMode) {
      debugPrint('==================== [AUTH REPO: LOGIN REQUEST] ====================');
      debugPrint('Action: signInWithEmailAndPassword');
      debugPrint('Email: $email');
      debugPrint('Timestamp: ${DateTime.now().toIso8601String()}');
      debugPrint('====================================================================');
    }
    try {
      final credential = await _auth.signInWithEmailAndPassword(email: email, password: password);
      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: LOGIN RESPONSE] ====================');
        debugPrint('Status: Authentication Successful');
        debugPrint('UID: ${credential.user?.uid}');
        debugPrint('Email: ${credential.user?.email}');
        debugPrint('Email Verified: ${credential.user?.emailVerified}');
        debugPrint('=====================================================================');
      }
      return credential;
    } on FirebaseAuthException catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: LOGIN FIREBASE ERROR] ====================');
        debugPrint('Code: ${e.code}');
        debugPrint('Message: ${e.message}');
        debugPrint('===========================================================================');
      }
      switch (e.code) {
        case 'user-not-found':
          throw 'No account found with this email. Please sign up first.';
        case 'wrong-password':
          throw 'Incorrect password. Please try again.';
        case 'invalid-email':
          throw 'The email address is invalid. Please check and try again.';
        case 'user-disabled':
          throw 'This account has been disabled. Please contact support.';
        default:
          throw 'Login failed: ${e.message ?? 'Unknown error.'}';
      }
    } on PlatformException catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: LOGIN PLATFORM ERROR] ====================');
        debugPrint('Error: ${e.message}');
        debugPrint('===========================================================================');
      }
      throw 'Platform error: ${e.message ?? 'Unexpected issue occurred.'}';
    } on FormatException {
      throw 'Invalid input format. Please check your data.';
    } catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: LOGIN UNEXPECTED ERROR] ====================');
        debugPrint('Error: $e');
        debugPrint('=============================================================================');
      }
      throw 'An unexpected error occurred during login. Please try again.';
    }
  }


  /// Register a new user with email and password.
  Future<UserCredential> registerWithEmailAndPassword(String email, String password) async {
    if (kDebugMode) {
      debugPrint('==================== [AUTH REPO: REGISTER REQUEST] ====================');
      debugPrint('Action: createUserWithEmailAndPassword');
      debugPrint('Email: $email');
      debugPrint('Timestamp: ${DateTime.now().toIso8601String()}');
      debugPrint('=======================================================================');
    }
    try {
      final credential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: REGISTER RESPONSE] ====================');
        debugPrint('Status: User Created Successfully');
        debugPrint('UID: ${credential.user?.uid}');
        debugPrint('Email: ${credential.user?.email}');
        debugPrint('========================================================================');
      }
      return credential;
    } on FirebaseAuthException catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: REGISTER FIREBASE ERROR] ====================');
        debugPrint('Code: ${e.code}');
        debugPrint('Message: ${e.message}');
        debugPrint('==============================================================================');
      }
      // Provide specific, user-friendly messages
      switch (e.code) {
        case 'email-already-in-use':
          throw 'This email is already registered. Please log in instead.';
        case 'invalid-email':
          throw 'The email address is invalid. Please check and try again.';
        case 'weak-password':
          throw 'Your password is too weak. Please choose a stronger one.';
        default:
          throw 'Registration failed: ${e.message ?? 'Unknown error.'}';
      }
    } on PlatformException catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: REGISTER PLATFORM ERROR] ====================');
        debugPrint('Error: ${e.message}');
        debugPrint('==============================================================================');
      }
      throw 'Platform error: ${e.message ?? 'Unexpected issue occurred.'}';
    } on FormatException {
      throw 'Invalid input format. Please check your data.';
    } catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: REGISTER UNEXPECTED ERROR] ====================');
        debugPrint('Error: $e');
        debugPrint('================================================================================');
      }
      throw 'An unexpected error occurred during registration. Please try again.';
    }
  }

  /// [EmailVerification] - Mail Verification
  Future<void> sendEmailVerification() async {
    if (kDebugMode) {
      debugPrint('==================== [AUTH REPO: SEND EMAIL VERIFICATION REQUEST] ====================');
      debugPrint('Action: sendEmailVerification');
      debugPrint('Current User: ${_auth.currentUser?.email} (UID: ${_auth.currentUser?.uid})');
      debugPrint('Timestamp: ${DateTime.now().toIso8601String()}');
      debugPrint('======================================================================================');
    }
    try {
      final user = _auth.currentUser;
      if (user == null) throw 'No authenticated user found.';
      await user.sendEmailVerification();
      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: SEND EMAIL VERIFICATION RESPONSE] ====================');
        debugPrint('Status: Verification Email Sent Successfully');
        debugPrint('User: ${user.email}');
        debugPrint('=======================================================================================');
      }
    } on FirebaseAuthException catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: EMAIL VERIFICATION FIREBASE ERROR] ====================');
        debugPrint('Code: ${e.code}');
        debugPrint('Message: ${e.message}');
        debugPrint('========================================================================================');
      }
      // Handle Firebase authentication specific errors
      switch (e.code) {
        case 'user-not-found':
          throw 'No user found for this email.';
        case 'invalid-email':
          throw 'The provided email address is invalid. Please check and try again.';
        case 'too-many-requests':
          throw 'Too many requests. Please wait a moment and try again.';
        default:
          throw 'Authentication error: ${e.message ?? 'Unknown FirebaseAuth error occurred.'}';
      }
    } on FirebaseException catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: EMAIL VERIFICATION FIREBASE EXCEPTION] ====================');
        debugPrint('Error: ${e.message}');
        debugPrint('============================================================================================');
      }
      throw 'Firebase error: ${e.message ?? 'An unexpected Firebase issue occurred.'}';
    } on PlatformException catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: EMAIL VERIFICATION PLATFORM ERROR] ====================');
        debugPrint('Error: ${e.message}');
        debugPrint('========================================================================================');
      }
      throw 'Platform error: ${e.message ?? 'A platform-related issue occurred.'}';
    } on FormatException {
      throw 'Invalid input format. Please verify your data and try again.';
    } catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: EMAIL VERIFICATION UNEXPECTED ERROR] ====================');
        debugPrint('Error: $e');
        debugPrint('==========================================================================================');
      }
      throw 'An unexpected error occurred while sending the verification email. Please try again.';
    }
  }

  /// Forgot Password
  Future<void> sendResetPasswordEmail(String email) async {
    if (kDebugMode) {
      debugPrint('==================== [AUTH REPO: RESET PASSWORD REQUEST] ====================');
      debugPrint('Action: sendPasswordResetEmail');
      debugPrint('Email: $email');
      debugPrint('Timestamp: ${DateTime.now().toIso8601String()}');
      debugPrint('=============================================================================');
    }
    try {
      await _auth.sendPasswordResetEmail(email: email);
      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: RESET PASSWORD RESPONSE] ====================');
        debugPrint('Status: Password Reset Email Sent Successfully');
        debugPrint('Target Email: $email');
        debugPrint('==============================================================================');
      }
    } on FirebaseAuthException catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: RESET PASSWORD FIREBASE ERROR] ====================');
        debugPrint('Code: ${e.code}');
        debugPrint('Message: ${e.message}');
        debugPrint('====================================================================================');
      }
      // Handle Firebase authentication specific errors
      switch (e.code) {
        case 'user-not-found':
          throw 'No user found for this email.';
        case 'invalid-email':
          throw 'The provided email address is invalid. Please check and try again.';
        case 'too-many-requests':
          throw 'Too many requests. Please wait a moment and try again.';
        default:
          throw 'Authentication error: ${e.message ?? 'Unknown FirebaseAuth error occurred.'}';
      }
    } on FirebaseException catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: RESET PASSWORD FIREBASE EXCEPTION] ====================');
        debugPrint('Error: ${e.message}');
        debugPrint('========================================================================================');
      }
      throw 'Firebase error: ${e.message ?? 'An unexpected Firebase issue occurred.'}';
    } on PlatformException catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: RESET PASSWORD PLATFORM ERROR] ====================');
        debugPrint('Error: ${e.message}');
        debugPrint('====================================================================================');
      }
      throw 'Platform error: ${e.message ?? 'A platform-related issue occurred.'}';
    } on FormatException {
      throw 'Invalid input format. Please verify your data and try again.';
    } catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: RESET PASSWORD UNEXPECTED ERROR] ====================');
        debugPrint('Error: $e');
        debugPrint('======================================================================================');
      }
      throw 'An unexpected error occurred while sending the verification email. Please try again.';
    }
  }

  /* ------------------------- Social Sign In ------------------------- */
  /// Google Sign In
  Future<UserCredential?> signInWithGoogle() async {
    if (kDebugMode) {
      debugPrint('==================== [AUTH REPO: GOOGLE SIGN-IN REQUEST] ====================');
      debugPrint('Action: signInWithGoogle');
      debugPrint('Timestamp: ${DateTime.now().toIso8601String()}');
      debugPrint('=============================================================================');
    }
    try {
      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

      // Obtain the auth details from the request
      final GoogleSignInAuthentication? googleAuth = await googleUser?.authentication;

      // Create a new credential
      final credentials = GoogleAuthProvider.credential(
        accessToken: googleAuth?.accessToken,
        idToken: googleAuth?.idToken,
      );

      // Sign in with Firebase
      final userCredential = await _auth.signInWithCredential(credentials);
      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: GOOGLE SIGN-IN RESPONSE] ====================');
        debugPrint('Status: Google Sign-In Successful');
        debugPrint('UID: ${userCredential.user?.uid}');
        debugPrint('Email: ${userCredential.user?.email}');
        debugPrint('Display Name: ${userCredential.user?.displayName}');
        debugPrint('==============================================================================');
      }
      return userCredential;

    } on FirebaseAuthException catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: GOOGLE SIGN-IN FIREBASE ERROR] ====================');
        debugPrint('Code: ${e.code}');
        debugPrint('Message: ${e.message}');
        debugPrint('====================================================================================');
      }
      throw e.message ?? 'A Firebase authentication error occurred.';
    } on FirebaseException catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: GOOGLE SIGN-IN FIREBASE EXCEPTION] ====================');
        debugPrint('Error: ${e.message}');
        debugPrint('========================================================================================');
      }
      throw e.message ?? 'A Firebase error occurred.';
    } on PlatformException catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: GOOGLE SIGN-IN PLATFORM ERROR] ====================');
        debugPrint('Error: ${e.message}');
        debugPrint('====================================================================================');
      }
      throw e.message ?? 'A platform-specific error occurred.';
    } catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: GOOGLE SIGN-IN UNEXPECTED ERROR] ====================');
        debugPrint('Error: $e');
        debugPrint('======================================================================================');
      }
      return null;
    }
  }


  /// Logout current user
  Future<void> logout() async {
    if (kDebugMode) {
      debugPrint('==================== [AUTH REPO: LOGOUT REQUEST] ====================');
      debugPrint('Action: signOut');
      debugPrint('Current User: ${_auth.currentUser?.email} (UID: ${_auth.currentUser?.uid})');
      debugPrint('Timestamp: ${DateTime.now().toIso8601String()}');
      debugPrint('=====================================================================');
    }
    try {
      await FirebaseAuth.instance.signOut();
      if (Get.isRegistered<UserController>()) {
        Get.find<UserController>().resetUserState();
      }
      if (Get.isRegistered<NavigationController>()) {
        Get.find<NavigationController>().resetIndex();
      }
      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: LOGOUT RESPONSE] ====================');
        debugPrint('Status: User Signed Out Successfully');
        debugPrint('======================================================================');
      }
      Get.offAllNamed(AppRoutes.login);
    } on FirebaseAuthException catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: LOGOUT FIREBASE ERROR] ====================');
        debugPrint('Code: ${e.code}');
        debugPrint('Message: ${e.message}');
        debugPrint('============================================================================');
      }
      switch (e.code) {
        case 'user-not-found':
          throw 'No user found for this email.';
        case 'invalid-email':
          throw 'The provided email address is invalid.';
        case 'too-many-requests':
          throw 'Too many requests. Please wait and try again.';
        default:
          throw 'Authentication error: ${e.message ?? 'Unknown FirebaseAuth error.'}';
      }
    } on FirebaseException catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: LOGOUT FIREBASE EXCEPTION] ====================');
        debugPrint('Error: ${e.message}');
        debugPrint('================================================================================');
      }
      throw 'Firebase error: ${e.message ?? 'An unexpected Firebase issue occurred.'}';
    } on PlatformException catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: LOGOUT PLATFORM ERROR] ====================');
        debugPrint('Error: ${e.message}');
        debugPrint('============================================================================');
      }
      throw 'Platform error: ${e.message ?? 'A platform-related issue occurred.'}';
    } on FormatException {
      throw 'Invalid input format. Please verify your data and try again.';
    } catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: LOGOUT UNEXPECTED ERROR] ====================');
        debugPrint('Error: $e');
        debugPrint('==============================================================================');
      }
      throw 'An unexpected error occurred while logging out. Please try again.';
    }
  }

  /// [ReAuthenticate] - Re-Authenticate with Email and Password
  Future<void> reAuthenticateWithEmailAndPassword(String email, String password) async {
    if (kDebugMode) {
      debugPrint('==================== [AUTH REPO: RE-AUTHENTICATE REQUEST] ====================');
      debugPrint('Action: reAuthenticateWithCredential');
      debugPrint('Email: $email');
      debugPrint('Timestamp: ${DateTime.now().toIso8601String()}');
      debugPrint('=============================================================================');
    }
    try {
      // Create a credential
      AuthCredential credential = EmailAuthProvider.credential(email: email, password: password);

      // Re-authenticate
      await _auth.currentUser!.reauthenticateWithCredential(credential);

      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: RE-AUTHENTICATE RESPONSE] ====================');
        debugPrint('Status: Re-Authentication Successful');
        debugPrint('==============================================================================');
      }
    } on FirebaseAuthException catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: RE-AUTHENTICATE FIREBASE ERROR] ====================');
        debugPrint('Code: ${e.code}');
        debugPrint('Message: ${e.message}');
        debugPrint('=====================================================================================');
      }
      switch (e.code) {
        case 'wrong-password':
          throw 'Incorrect password. Please try again.';
        case 'user-mismatch':
          throw 'The credential does not match the current user.';
        case 'user-not-found':
          throw 'User not found.';
        case 'invalid-credential':
          throw 'Invalid credential provided. Please check your credentials.';
        default:
          throw e.message ?? 'Authentication error occurred.';
      }
    } on FirebaseException catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: RE-AUTHENTICATE FIREBASE EXCEPTION] ====================');
        debugPrint('Error: ${e.message}');
        debugPrint('=========================================================================================');
      }
      throw e.message ?? 'A Firebase error occurred.';
    } on PlatformException catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: RE-AUTHENTICATE PLATFORM ERROR] ====================');
        debugPrint('Error: ${e.message}');
        debugPrint('=====================================================================================');
      }
      throw e.message ?? 'A platform error occurred.';
    } catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: RE-AUTHENTICATE UNEXPECTED ERROR] ====================');
        debugPrint('Error: $e');
        debugPrint('=======================================================================================');
      }
      throw 'Something went wrong. Please try again';
    }
  }

  /// [DeleteAccount] - Delete User Account
  Future<void> deleteAccount() async {
    if (kDebugMode) {
      debugPrint('==================== [AUTH REPO: DELETE ACCOUNT REQUEST] ====================');
      debugPrint('Action: deleteAccount');
      debugPrint('UID: ${_auth.currentUser?.uid}');
      debugPrint('Timestamp: ${DateTime.now().toIso8601String()}');
      debugPrint('=============================================================================');
    }
    try {
      final user = _auth.currentUser;
      if (user == null) throw 'No authenticated user found.';
      final uid = user.uid;

      // Delete Firestore user record
      final userRepo = Get.isRegistered<UserRepository>()
          ? Get.find<UserRepository>()
          : Get.put<UserRepository>(UserRepository(), permanent: true);
      await userRepo.removeUserRecord(uid);

      // Delete Firebase Auth user
      await user.delete();
      if (Get.isRegistered<UserController>()) {
        Get.find<UserController>().resetUserState();
      }
      if (Get.isRegistered<NavigationController>()) {
        Get.find<NavigationController>().resetIndex();
      }

      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: DELETE ACCOUNT RESPONSE] ====================');
        debugPrint('Status: Account Deleted Successfully');
        debugPrint('==============================================================================');
      }
    } on FirebaseAuthException catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: DELETE ACCOUNT FIREBASE ERROR] ====================');
        debugPrint('Code: ${e.code}');
        debugPrint('Message: ${e.message}');
        debugPrint('====================================================================================');
      }
      switch (e.code) {
        case 'requires-recent-login':
          throw 'This operation is sensitive and requires recent authentication. Log in again before retrying this request.';
        default:
          throw e.message ?? 'Authentication error occurred.';
      }
    } on FirebaseException catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: DELETE ACCOUNT FIREBASE EXCEPTION] ====================');
        debugPrint('Error: ${e.message}');
        debugPrint('========================================================================================');
      }
      throw e.message ?? 'A Firebase error occurred.';
    } on PlatformException catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: DELETE ACCOUNT PLATFORM ERROR] ====================');
        debugPrint('Error: ${e.message}');
        debugPrint('====================================================================================');
      }
      throw e.message ?? 'A platform error occurred.';
    } catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [AUTH REPO: DELETE ACCOUNT UNEXPECTED ERROR] ====================');
        debugPrint('Error: $e');
        debugPrint('======================================================================================');
      }
      throw 'Something went wrong. Please try again';
    }
  }

}
