import 'dart:io';

import 'package:ecom/common/widgets/dialogs/app_dialog.dart';
import 'package:ecom/common/widgets/image_source_picker/image_source_picker_sheet.dart';
import 'package:ecom/common/widgets/profile_image_cropper/profile_image_cropper.dart';
import 'package:ecom/data/repositories/AuthenticationRepository/authentication_repository.dart';
import 'package:ecom/data/repositories/user/user_repository.dart';
import 'package:ecom/data/services/cloudinary_service.dart';
import 'package:ecom/features/authentication/screens/login/login_screen.dart';
import 'package:ecom/features/personalization/models/user_model.dart';
import 'package:ecom/features/personalization/screens/profile/widgets/re_authentication_user_login.dart';
import 'package:ecom/utils/constants/app_text.dart';
import 'package:ecom/utils/constants/cloudinary_constants.dart';
import 'package:ecom/utils/constants/images.dart';
import 'package:ecom/utils/helpers/network_manager.dart';
import 'package:ecom/utils/local_storage/storage_utility.dart';
import 'package:ecom/utils/popups/full_screen_loader.dart';
import 'package:ecom/utils/popups/loaders.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class UserController extends GetxController {
  static UserController get instance =>
      Get.isRegistered<UserController>() ? Get.find<UserController>() : Get.put(
          UserController());

  final profileLoading = false.obs;
  final imageUploading = false.obs;
  Rx<UserModel> user = UserModel.empty().obs;
  final userRepo = Get.isRegistered<UserRepository>() ? Get.find<
      UserRepository>() : Get.put(UserRepository());

  final hidePassword = false.obs;
  final verifyEmail = TextEditingController();
  final verifyPassword = TextEditingController();
  GlobalKey<FormState> reAuthFormKey = GlobalKey<FormState>();

  /// Fetches the current user's profile record as soon as the controller initializes.
  @override
  void onInit() {
    super.onInit();
    fetchUserRecord();
  }

  /// Loads the signed-in user's details from Firestore into reactive state.
  Future<void> fetchUserRecord() async {
    try {
      final authUser = FirebaseAuth.instance.currentUser;
      if (authUser == null) {
        user(UserModel.empty());
        return;
      }

      profileLoading.value = true;
      if (kDebugMode) {
        debugPrint('==================== [USER CONTROLLER - FETCH RECORD REQUEST] ====================');
        debugPrint('Action: fetchUserDetails for UID: ${authUser.uid}');
        debugPrint('==================================================================================');
      }
      final fetchedUser = await userRepo.fetchUserDetails();
      user(fetchedUser);
      if (kDebugMode) {
        debugPrint('==================== [USER CONTROLLER - FETCH RECORD RESPONSE] ====================');
        debugPrint('Fetched User: ${fetchedUser.toJson()}');
        debugPrint('===================================================================================');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [USER CONTROLLER - FETCH RECORD ERROR] ====================');
        debugPrint('Error: $e');
        debugPrint('================================================================================');
      }
      user(UserModel.empty());
    } finally {
      profileLoading.value = false;
    }
  }

  /// Creates and persists a Firestore user record after social or first-time sign-in.
  Future<void> saveUserRecord(UserCredential? userCredential) async {
    try {
      await fetchUserRecord();

      if (user.value.id.isEmpty) {
        if (userCredential != null) {
          final nameParts = UserModel.nameParts(
            userCredential.user!.displayName ?? '',
          );
          final userName = UserModel.generateUsername(
            userCredential.user!.displayName ?? '',
          );

          final user = UserModel(
            id: userCredential.user!.uid,
            firstName: nameParts[0],
            lastName: nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '',
            username: userName,
            email: userCredential.user!.email ?? '',
            phoneNumber: userCredential.user!.phoneNumber ?? '',
            profilePicture: userCredential.user!.photoURL ?? '',
          );

          if (kDebugMode) {
            debugPrint('==================== [USER CONTROLLER - SAVE RECORD REQUEST] ====================');
            debugPrint('Action: saveUserRecord from provider');
            debugPrint('Payload: ${user.toJson()}');
            debugPrint('=================================================================================');
          }

          await userRepo.saveUserRecord(user);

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
        FullScreenLoader.stopLoading();
        Get.offAll(() => const LoginScreen());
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
      FullScreenLoader.stopLoading();
      Get.offAll(() => const LoginScreen());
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
      throw e.message ?? 'Platform error occurred (${e.code}).';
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
