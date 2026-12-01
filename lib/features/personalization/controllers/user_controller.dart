import 'dart:async';
import 'dart:io';

import 'package:ecom/common/widgets/dialogs/app_dialog.dart';
import 'package:ecom/common/widgets/image_source_picker/image_source_picker_sheet.dart';
import 'package:ecom/common/widgets/profile_image_cropper/profile_image_cropper.dart';
import 'package:ecom/data/repositories/authentication/authentication_repository.dart';
import 'package:ecom/data/repositories/user/user_repository.dart';
import 'package:ecom/data/services/cloudinary_service.dart';
import 'package:ecom/features/personalization/models/user_model.dart';
import 'package:ecom/features/personalization/screens/profile/widgets/re_authentication_user_login.dart';
import 'package:ecom/routes/app_routes.dart';
import 'package:ecom/utils/constants/app_text.dart';
import 'package:ecom/utils/constants/cloudinary_constants.dart';
import 'package:ecom/utils/constants/images.dart';
import 'package:ecom/utils/exceptions/firebase_exceptions.dart';
import 'package:ecom/utils/exceptions/platform_exceptions.dart';
import 'package:ecom/utils/helpers/network_manager.dart';
import 'package:ecom/utils/local_storage/storage_utility.dart';
import 'package:ecom/utils/popups/full_screen_loader.dart';
import 'package:ecom/utils/popups/loaders.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class UserController extends GetxController {
  UserController({
    UserRepository? repository,
    User? Function()? currentAuthUserProvider,
    Future<UserFetchResult> Function()? fetchUserDetailsOverride,
  })  : _repository = repository,
        _currentAuthUserProvider = currentAuthUserProvider,
        _fetchUserDetailsOverride = fetchUserDetailsOverride;

  static UserController get instance => Get.isRegistered<UserController>()
      ? Get.find<UserController>()
      : Get.put<UserController>(UserController(), permanent: true);

  final UserRepository? _repository;
  final User? Function()? _currentAuthUserProvider;
  final Future<UserFetchResult> Function()? _fetchUserDetailsOverride;

  final profileLoading = false.obs;
  final imageUploading = false.obs;
  final profileError = RxnString();
  final isProfileMissing = false.obs;
  final isSessionExpired = false.obs;
  final hasLoadedProfile = false.obs;
  Rx<UserModel> user = UserModel.empty().obs;

  UserRepository get userRepo => _repository ?? UserRepository.instance;

  final hidePassword = false.obs;
  final verifyEmail = TextEditingController();
  final verifyPassword = TextEditingController();
  GlobalKey<FormState> reAuthFormKey = GlobalKey<FormState>();

  Future<void>? _activeFetchFuture;
  String? _lastFetchedUid;

  User? get _currentAuthUser {
    final provider = _currentAuthUserProvider;
    if (provider != null) {
      return provider();
    }
    if (Get.isRegistered<AuthenticationRepository>()) {
      return AuthenticationRepository.instance.authUser;
    }
    if (Firebase.apps.isNotEmpty) {
      return FirebaseAuth.instance.currentUser;
    }
    return null;
  }

  /// Display-safe user name that falls back to Firebase Auth metadata if needed.
  String get displayName {
    final full = user.value.fullName.trim();
    if (full.isNotEmpty) return full;
    return authDisplayNameFallback;
  }

  /// Display-safe email that falls back to Firebase Auth email if needed.
  String get displayEmail {
    final email = user.value.email.trim();
    if (email.isNotEmpty) return email;
    return _currentAuthUser?.email?.trim() ?? '';
  }

  String get authDisplayNameFallback {
    final authUser = _currentAuthUser;
    if (authUser == null) return 'User';
    final display = authUser.displayName?.trim() ?? '';
    if (display.isNotEmpty) return display;
    final email = authUser.email?.trim() ?? '';
    if (email.contains('@')) return email.split('@').first;
    return 'User';
  }

  /// Fetches the current user's profile record only when an authenticated user exists.
  @override
  void onInit() {
    super.onInit();
    if (_fetchUserDetailsOverride != null || _currentAuthUser != null) {
      ensureUserLoaded();
    }
  }

  @override
  void onClose() {
    verifyEmail.dispose();
    verifyPassword.dispose();
    super.onClose();
  }

  /// Ensures user details are fetched once per active session without duplicate calls.
  Future<void> ensureUserLoaded() {
    final active = _activeFetchFuture;
    if (active != null) return active;

    final uid = _currentAuthUser?.uid;
    final alreadyLoadedForSession = _fetchUserDetailsOverride != null ||
        (uid != null && uid.isNotEmpty && _lastFetchedUid == uid);
    if (alreadyLoadedForSession &&
        hasLoadedProfile.value &&
        profileError.value == null &&
        !isProfileMissing.value) {
      return Future<void>.value();
    }

    return fetchUserRecord();
  }

  /// Loads the signed-in user's details from Firestore into reactive state.
  Future<void> fetchUserRecord({bool forceRefresh = false}) {
    final active = _activeFetchFuture;
    if (active != null) return active;

    if (!forceRefresh &&
        _fetchUserDetailsOverride == null &&
        _lastFetchedUid != null &&
        _lastFetchedUid == _currentAuthUser?.uid &&
        hasLoadedProfile.value &&
        profileError.value == null &&
        !isProfileMissing.value) {
      return Future<void>.value();
    }

    final future = _performFetchUserRecord();
    _activeFetchFuture = future;
    return future;
  }

  Future<void> _performFetchUserRecord() async {
    try {
      final authUser = _currentAuthUser;
      if (_fetchUserDetailsOverride == null && authUser == null) {
        user(UserModel.empty());
        profileError.value = null;
        isProfileMissing.value = false;
        isSessionExpired.value = false;
        hasLoadedProfile.value = false;
        _lastFetchedUid = null;
        return;
      }

      profileLoading.value = true;
      profileError.value = null;
      isSessionExpired.value = false;

      if (kDebugMode) {
        debugPrint('==================== [USER CONTROLLER - FETCH RECORD REQUEST] ====================');
        debugPrint('Action: fetchUserDetails for UID: ${authUser?.uid ?? 'test'}');
        debugPrint('==================================================================================');
      }

      final result = await _fetchWithTransientRetry();

      switch (result.status) {
        case UserFetchStatus.success:
          user(result.user);
          isProfileMissing.value = false;
          isSessionExpired.value = false;
          profileError.value = null;
          hasLoadedProfile.value = true;
          _lastFetchedUid = result.user.id.isNotEmpty ? result.user.id : authUser?.uid;
          break;
        case UserFetchStatus.missingDocument:
        case UserFetchStatus.emptyData:
          user(result.user);
          isProfileMissing.value = true;
          isSessionExpired.value = false;
          profileError.value = null;
          hasLoadedProfile.value = true;
          _lastFetchedUid = authUser?.uid;
          break;
        case UserFetchStatus.unauthenticated:
          user(UserModel.empty());
          isProfileMissing.value = false;
          isSessionExpired.value = true;
          profileError.value = result.message ?? 'Your session has expired. Please sign in again.';
          hasLoadedProfile.value = false;
          _lastFetchedUid = null;
          break;
      }

      if (kDebugMode) {
        debugPrint('==================== [USER CONTROLLER - FETCH RECORD RESPONSE] ====================');
        debugPrint('Status: ${result.status} | Fetched User: ${user.value.toJson()}');
        debugPrint('===================================================================================');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [USER CONTROLLER - FETCH RECORD ERROR] ====================');
        debugPrint('Error: $e');
        debugPrint('================================================================================');
      }

      final authUser = _currentAuthUser;
      if (authUser != null && user.value.id != authUser.uid) {
        user(UserRepository.buildFallbackUserFromAuth(authUser));
      } else if (authUser == null) {
        user(UserModel.empty());
      }

      if (e is UserFetchException && e.type == UserFetchErrorType.sessionExpired) {
        isSessionExpired.value = true;
      }
      profileError.value = e.toString();
    } finally {
      profileLoading.value = false;
      _activeFetchFuture = null;
    }
  }

  Future<UserFetchResult> _fetchWithTransientRetry() async {
    final override = _fetchUserDetailsOverride;
    Future<UserFetchResult> execute() => override != null
        ? override()
        : userRepo.fetchUserDetailsWithStatus();

    try {
      return await execute();
    } on UserFetchException catch (e) {
      final shouldRetry = e.type == UserFetchErrorType.timeout ||
          e.type == UserFetchErrorType.unavailable;
      if (!shouldRetry) rethrow;

      await Future<void>.delayed(const Duration(milliseconds: 500));
      return await execute();
    }
  }

  /// Retries loading the user profile after an error or missing-profile state.
  Future<void> retryFetchUserRecord() => fetchUserRecord(forceRefresh: true);

  /// Creates and saves a Firestore profile for an authenticated user missing one.
  Future<void> createMissingUserProfile() async {
    final authUser = _currentAuthUser;
    if (authUser == null) {
      isSessionExpired.value = true;
      profileError.value = 'Your session has expired. Please sign in again.';
      return;
    }

    try {
      profileLoading.value = true;
      profileError.value = null;

      final isConnected = await NetworkManager.instance.isConnected();
      if (!isConnected) {
        profileError.value = 'No internet connection. Please reconnect and try again.';
        return;
      }

      final defaultUser = UserRepository.buildFallbackUserFromAuth(authUser);
      await userRepo.saveUserRecord(defaultUser);
      user(defaultUser);
      isProfileMissing.value = false;
      hasLoadedProfile.value = true;
      _lastFetchedUid = defaultUser.id;
    } catch (e) {
      profileError.value = e.toString();
    } finally {
      profileLoading.value = false;
    }
  }

  /// Clears user-scoped reactive state (used on logout or account deletion).
  void resetUserState() {
    user(UserModel.empty());
    profileLoading.value = false;
    profileError.value = null;
    isProfileMissing.value = false;
    isSessionExpired.value = false;
    hasLoadedProfile.value = false;
    _lastFetchedUid = null;
  }

  /// Creates and persists a Firestore user record after social or first-time sign-in.
  Future<void> saveUserRecord(UserCredential? userCredential) async {
    try {
      await fetchUserRecord(forceRefresh: true);

      if (isProfileMissing.value || user.value.id.isEmpty) {
        if (userCredential != null && userCredential.user != null) {
          final authUser = userCredential.user!;
          final nameParts = UserModel.nameParts(authUser.displayName ?? '');
          final userName = UserModel.generateUsername(authUser.displayName ?? '');

          final newUser = UserModel(
            id: authUser.uid,
            firstName: nameParts.isNotEmpty && nameParts[0].isNotEmpty
                ? nameParts[0]
                : authDisplayNameFallback,
            lastName: nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '',
            username: userName,
            email: authUser.email ?? '',
            phoneNumber: authUser.phoneNumber ?? '',
            profilePicture: authUser.photoURL ?? '',
          );

          if (kDebugMode) {
            debugPrint('==================== [USER CONTROLLER - SAVE RECORD REQUEST] ====================');
            debugPrint('Action: saveUserRecord from provider');
            debugPrint('Payload: ${newUser.toJson()}');
            debugPrint('=================================================================================');
          }

          await userRepo.saveUserRecord(newUser);
          user(newUser);
          isProfileMissing.value = false;
          profileError.value = null;
          hasLoadedProfile.value = true;
          _lastFetchedUid = newUser.id;

          if (kDebugMode) {
            debugPrint('==================== [USER CONTROLLER - SAVE RECORD RESPONSE] ====================');
            debugPrint('Status: User record saved');
            debugPrint('==================================================================================');
          }
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [USER CONTROLLER - SAVE RECORD ERROR] ====================');
        debugPrint('Error: $e');
        debugPrint('================================================================================');
      }
      AppLoaders.warningSnackBar(
        title: AppText.dataNotSaved,
        message: AppText.dataNotSavedMessage,
      );
    }
  }

  /// Prompts the user to confirm permanent account deletion before proceeding.
  void deleteAccountWarningPopup() {
    AppDialog.showDelete(
      title: AppText.deleteAccountTitle,
      message: AppText.deleteAccountMessage,
      onConfirm: deleteUserAccount,
    );
  }

  /// Re-authenticates the user based on sign-in provider and deletes their account.
  void deleteUserAccount() async {
    try {
      FullScreenLoader.openLoadingDialog(
          AppText.processing, AppImages.bubbleLoading);

      final isConnected = await NetworkManager.instance.isConnected();
      if (!isConnected) {
        FullScreenLoader.stopLoading();
        return;
      }

      final auth = AuthenticationRepository.instance;
      final authUser = auth.authUser;

      if (authUser == null) {
        FullScreenLoader.stopLoading();
        AppLoaders.warningSnackBar(
          title: AppText.errorTitle,
          message: AppText.noAuthenticatedUser,
        );
        return;
      }

      final provider = authUser.providerData.isNotEmpty
          ? authUser.providerData.map((e) => e.providerId).first
          : 'password';

      if (provider == 'google.com') {
        await auth.signInWithGoogle();
        await auth.deleteAccount();
        resetUserState();
        FullScreenLoader.stopLoading();
        Get.offAllNamed(AppRoutes.login);
      } else {
        FullScreenLoader.stopLoading();
        verifyEmail.text = authUser.email ?? user.value.email;
        Get.to(() => const ReAuthLoginForm());
      }
    } catch (e) {
      FullScreenLoader.stopLoading();
      AppLoaders.warningSnackBar(title: AppText.ohSnap, message: e.toString());
    }
  }

  /// Verifies email and password credentials before completing account deletion.
  Future<void> reAuthenticateEmailAndPassword() async {
    try {
      FullScreenLoader.openLoadingDialog(
        AppText.processingTitle,
        AppImages.bubbleLoading,
      );

      final isConnected = await NetworkManager.instance.isConnected();
      if (!isConnected) {
        FullScreenLoader.stopLoading();
        return;
      }

      if (!reAuthFormKey.currentState!.validate()) {
        FullScreenLoader.stopLoading();
        return;
      }

      await AuthenticationRepository.instance
          .reAuthenticateWithEmailAndPassword(
        verifyEmail.text.trim(),
        verifyPassword.text.trim(),
      );

      await AuthenticationRepository.instance.deleteAccount();
      resetUserState();
      FullScreenLoader.stopLoading();
      Get.offAllNamed(AppRoutes.login);
    } catch (e) {
      FullScreenLoader.stopLoading();
      AppLoaders.warningSnackBar(
        title: AppText.ohSnap,
        message: e.toString(),
      );
    }
  }

  /// Uploads an image to Cloudinary and returns full metadata including delete tokens.
  Future<CloudinaryUploadResult> uploadImageWithDetails(
    XFile image, {
    String? folder,
  }) async {
    try {
      return await CloudinaryService.uploadImageWithDetails(
        image,
        folder: folder,
      );
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      if (e is String) rethrow;
      throw AppText.genericErrorMessage;
    }
  }

  /// Uploads an image to Cloudinary and returns only its secure download URL.
  Future<String> uploadImage(XFile image, {String? folder}) async {
    final result = await uploadImageWithDetails(image, folder: folder);
    return result.secureUrl;
  }

  /// Builds the local storage key for a user's last Cloudinary profile delete token.
  String _deleteTokenKey(String uid) =>
      '${CloudinaryConstants.profileDeleteTokenKeyPrefix}$uid';
  /// Builds the local storage key for when the profile delete token was saved.
  String _deleteTokenAtKey(String uid) =>
      '${CloudinaryConstants.profileDeleteTokenAtKeyPrefix}$uid';

  /// Cleans up the previous Cloudinary profile image if its delete token is still valid.
  Future<void> _deletePreviousProfileImageIfPossible(String uid) async {
    final storage = AppLocalStorage();
    final previousToken = storage.readData<String>(_deleteTokenKey(uid));
    final savedAtMs = storage.readData<int>(_deleteTokenAtKey(uid));

    if (previousToken == null || previousToken.isEmpty || savedAtMs == null) {
      if (kDebugMode) {
        debugPrint(
          '[PROFILE IMAGE CLEANUP] Skipped: no previous delete_token stored for UID $uid.',
        );
      }
      return;
    }

    final savedAt = DateTime.fromMillisecondsSinceEpoch(savedAtMs);
    if (DateTime.now().difference(savedAt) <
        CloudinaryConstants.deleteTokenMaxAge) {
      final deleted = await CloudinaryService.deleteByToken(previousToken);
      if (kDebugMode) {
        debugPrint(
          '[PROFILE IMAGE CLEANUP] deleteByToken result for UID $uid: $deleted',
        );
      }
    } else if (kDebugMode) {
      debugPrint(
        '[PROFILE IMAGE CLEANUP] Skipped: previous delete_token expired (>10 min).',
      );
    }

    await storage.removeData(_deleteTokenKey(uid));
    await storage.removeData(_deleteTokenAtKey(uid));
  }

  /// Stores or clears the latest Cloudinary delete token for future profile cleanup.
  Future<void> _saveProfileDeleteToken(String uid, String? deleteToken) async {
    final storage = AppLocalStorage();
    if (deleteToken != null && deleteToken.isNotEmpty) {
      await storage.saveData(_deleteTokenKey(uid), deleteToken);
      await storage.saveData(
        _deleteTokenAtKey(uid),
        DateTime.now().millisecondsSinceEpoch,
      );
      if (kDebugMode) {
        debugPrint(
          '[PROFILE IMAGE CLEANUP] Saved new delete_token for UID $uid (valid 10 min).',
        );
      }
    } else {
      await storage.removeData(_deleteTokenKey(uid));
      await storage.removeData(_deleteTokenAtKey(uid));
      if (kDebugMode) {
        debugPrint(
          '[PROFILE IMAGE CLEANUP] No delete_token in Cloudinary response. '
          'Enable "Return delete token" in upload preset "${CloudinaryService.uploadPresetName}".',
        );
      }
    }
  }

  /// Guides the user through picking, cropping, validating, and uploading a profile picture.
  Future<void> uploadUserProfilePicture({
    ImageSource? source,
  }) async {
    if (imageUploading.value) return;

    XFile? croppedTempFile;

    try {
      final initialContext = Get.context;
      final selectedSource = source ??
          (initialContext != null
              ? await ImageSourcePickerSheet.show(initialContext)
              : ImageSource.gallery);
      if (selectedSource == null) return;

      // Pick original PNG/JPG without pre-compression so alpha PNGs and sharp JPGs stay intact.
      final pickedImage = await ImagePicker().pickImage(
        source: selectedSource,
      );
      if (pickedImage == null) return;

      List<int>? headerBytes;
      try {
        headerBytes = await pickedImage.openRead(0, 12).first;
      } catch (_) {}
      if (!CloudinaryService.isPngOrJpg(pickedImage, headerBytes: headerBytes)) {
        AppLoaders.warningSnackBar(
          title: AppText.unsupportedFormatTitle,
          message: AppText.unsupportedImageFormatMessage,
        );
        return;
      }

      final XFile? imageToUpload = Get.key.currentState != null
          ? await Get.to<XFile?>(
              () => ProfileImageCropper(imageFile: pickedImage),
              fullscreenDialog: true,
            )
          : pickedImage;
      if (imageToUpload == null) return;
      if (imageToUpload != pickedImage) {
        croppedTempFile = imageToUpload;
      }

      final isConnected = await NetworkManager.instance.isConnected();
      if (!isConnected) return;

      final uid =
          AuthenticationRepository.instance.authUser?.uid ?? user.value.id;
      if (uid.isEmpty) {
        AppLoaders.errorSnackBar(
          title: AppText.ohSnap,
          message: AppText.userNotAuthenticated,
        );
        return;
      }

      imageUploading.value = true;

      final uploadResult = await uploadImageWithDetails(
        imageToUpload,
        folder: '${CloudinaryConstants.profileImagesFolder}/$uid',
      );

      // Save secure_url to Firestore: Users/{uid} → ProfilePicture
      await userRepo.updateSingleField({'ProfilePicture': uploadResult.secureUrl});

      user.value.profilePicture = uploadResult.secureUrl;
      user.refresh();

      // Best-effort cleanup of previous profile image within Cloudinary's 10-min delete_token window.
      await _deletePreviousProfileImageIfPossible(uid);
      await _saveProfileDeleteToken(uid, uploadResult.deleteToken);

      AppLoaders.successSnackBar(
        title: AppText.profileImageUpdatedTitle,
        message: AppText.profileImageUpdatedMessage,
      );
    } on FirebaseException catch (e) {
      AppLoaders.errorSnackBar(
        title: AppText.ohSnap,
        message: AppFirebaseException(e.code).message,
      );
    } on PlatformException catch (e) {
      AppLoaders.errorSnackBar(
        title: AppText.ohSnap,
        message: AppPlatformException(e.code).message,
      );
    } catch (e) {
      AppLoaders.errorSnackBar(
        title: AppText.ohSnap,
        message: e.toString(),
      );
    } finally {
      imageUploading.value = false;
      if (!kIsWeb &&
          croppedTempFile != null &&
          croppedTempFile.path.isNotEmpty) {
        try {
          final file = File(croppedTempFile.path);
          if (await file.exists()) {
            await file.delete();
          }
        } catch (_) {}
      }
    }
  }
}
