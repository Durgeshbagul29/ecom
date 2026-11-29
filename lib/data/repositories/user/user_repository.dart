import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecom/data/repositories/AuthenticationRepository/authentication_repository.dart';
import 'package:ecom/features/personalization/models/user_model.dart';
import 'package:ecom/utils/helpers/network_manager.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

enum UserFetchStatus {
  success,
  missingDocument,
  emptyData,
  unauthenticated,
}

enum UserFetchErrorType {
  noInternet,
  permissionDenied,
  sessionExpired,
  timeout,
  unavailable,
  invalidData,
  unknown,
}

class UserFetchException implements Exception {
  const UserFetchException({
    required this.type,
    required this.message,
  });

  final UserFetchErrorType type;
  final String message;

  @override
  String toString() => message;
}

class UserFetchResult {
  const UserFetchResult({
    required this.status,
    required this.user,
    this.message,
  });

  final UserFetchStatus status;
  final UserModel user;
  final String? message;
}

/// Repository class for user-related operations.
class UserRepository extends GetxController {
  static UserRepository get instance => Get.isRegistered<UserRepository>()
      ? Get.find<UserRepository>()
      : Get.put<UserRepository>(UserRepository(), permanent: true);

  static const Duration requestTimeout = Duration(seconds: 12);

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  User? get _currentAuthUser {
    if (Get.isRegistered<AuthenticationRepository>()) {
      return AuthenticationRepository.instance.authUser;
    }
    if (Firebase.apps.isNotEmpty) {
      return FirebaseAuth.instance.currentUser;
    }
    return null;
  }

  /// Builds a non-empty fallback [UserModel] from an authenticated Firebase user.
  static UserModel buildFallbackUserFromAuth(User authUser) {
    final displayName =
        (authUser.displayName != null && authUser.displayName!.trim().isNotEmpty)
            ? authUser.displayName!.trim()
            : (authUser.email != null && authUser.email!.contains('@')
                ? authUser.email!.split('@')[0]
                : 'User');
    final parts = UserModel.nameParts(displayName);
    final fName = parts.isNotEmpty ? parts[0] : displayName;
    final lName = parts.length > 1 ? parts.sublist(1).join(' ') : '';
    final uname = UserModel.generateUsername(displayName);

    return UserModel(
      id: authUser.uid,
      firstName: fName,
      lastName: lName,
      username: uname,
      email: authUser.email ?? '',
      phoneNumber: authUser.phoneNumber ?? '',
      profilePicture: authUser.photoURL ?? '',
    );
  }

  /// Save user data to Firestore.
  Future<void> saveUserRecord(UserModel user) async {
    if (kDebugMode) {
      debugPrint('==================== [USER REPO: SAVE USER REQUEST] ====================');
      debugPrint('Collection: Users | DocId: ${user.id}');
      debugPrint('Payload: ${user.toJson()}');
      debugPrint('Timestamp: ${DateTime.now().toIso8601String()}');
      debugPrint('========================================================================');
    }
    try {
      await _db
          .collection("Users")
          .doc(user.id)
          .set(user.toJson())
          .timeout(requestTimeout);
      if (kDebugMode) {
        debugPrint('==================== [USER REPO: SAVE USER RESPONSE] ====================');
        debugPrint('Status: Success - User record saved to Firestore');
        debugPrint('User ID: ${user.id}');
        debugPrint('=========================================================================');
      }
    } on TimeoutException {
      throw const UserFetchException(
        type: UserFetchErrorType.timeout,
        message: 'Saving profile timed out. Please check your connection and try again.',
      );
    } on FirebaseException catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [USER REPO: SAVE USER FIREBASE ERROR] ====================');
        debugPrint('Code: ${e.code} | Message: ${e.message}');
        debugPrint('===============================================================================');
      }
      // Handle specific Firebase Firestore errors
      switch (e.code) {
        case 'permission-denied':
          throw 'You do not have permission to save this data.';
        case 'unauthenticated':
          throw 'Your session has expired. Please log in again.';
        case 'unavailable':
        case 'deadline-exceeded':
          throw 'Firestore service is temporarily unavailable. Please try again later.';
        default:
          throw 'Failed to save user data: ${e.message ?? 'Unknown Firebase error.'}';
      }
    } on PlatformException catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [USER REPO: SAVE USER PLATFORM ERROR] ====================');
        debugPrint('Error: ${e.message}');
        debugPrint('================================================================================');
      }
      throw 'Platform error occurred: ${e.message ?? 'Unknown platform issue.'}';
    } on FormatException {
      throw 'Invalid data format. Please check your input and try again.';
    } catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [USER REPO: SAVE USER UNEXPECTED ERROR] ====================');
        debugPrint('Error: $e');
        debugPrint('=================================================================================');
      }
      throw 'Unexpected error occurred while saving user data. Please try again.';
    }
  }

  /// Fetches user details with explicit status (success, missing document, empty data, unauthenticated).
  Future<UserFetchResult> fetchUserDetailsWithStatus() async {
    final authUser = _currentAuthUser;
    final uid = authUser?.uid;
    if (authUser == null || uid == null || uid.isEmpty) {
      if (kDebugMode) {
        debugPrint('==================== [USER REPO: FETCH USER REQUEST] ====================');
        debugPrint('Status: No authenticated user UID found.');
        debugPrint('=========================================================================');
      }
      return UserFetchResult(
        status: UserFetchStatus.unauthenticated,
        user: UserModel.empty(),
        message: 'Your session has expired or is signed out. Please log in again.',
      );
    }

    if (kDebugMode) {
      debugPrint('==================== [USER REPO: FETCH USER REQUEST] ====================');
      debugPrint('Collection: Users | DocId: $uid');
      debugPrint('Timestamp: ${DateTime.now().toIso8601String()}');
      debugPrint('=========================================================================');
    }

    try {
      final isConnected = await NetworkManager.instance.isConnected();
      if (!isConnected) {
        try {
          final cachedSnapshot = await _db
              .collection("Users")
              .doc(uid)
              .get(const GetOptions(source: Source.cache))
              .timeout(const Duration(seconds: 3));
          if (cachedSnapshot.exists) {
            final cachedData = cachedSnapshot.data();
            if (cachedData != null && cachedData.isNotEmpty) {
              final cachedUser = UserModel.fromSnapshot(cachedSnapshot);
              if (!_isEmptyUserPayload(cachedUser)) {
                return UserFetchResult(
                  status: UserFetchStatus.success,
                  user: cachedUser,
                );
              }
            }
          }
        } catch (_) {}

        throw const UserFetchException(
          type: UserFetchErrorType.noInternet,
          message: 'No internet connection. Please check your connection and try again.',
        );
      }

      final documentSnapshot =
          await _db.collection("Users").doc(uid).get().timeout(requestTimeout);

      if (documentSnapshot.exists) {
        final rawData = documentSnapshot.data();
        if (rawData == null || rawData.isEmpty) {
          return UserFetchResult(
            status: UserFetchStatus.emptyData,
            user: buildFallbackUserFromAuth(authUser),
            message: 'Your user profile is empty. Set up your profile to continue.',
          );
        }

        final fetchedUser = UserModel.fromSnapshot(documentSnapshot);
        if (_isEmptyUserPayload(fetchedUser)) {
          return UserFetchResult(
            status: UserFetchStatus.emptyData,
            user: buildFallbackUserFromAuth(authUser),
            message: 'Your profile details are incomplete. Set up your profile to continue.',
          );
        }

        if (kDebugMode) {
          debugPrint('==================== [USER REPO: FETCH USER RESPONSE] ====================');
          debugPrint('Status: User record found');
          debugPrint('Data: ${fetchedUser.toJson()}');
          debugPrint('==========================================================================');
        }
        return UserFetchResult(
          status: UserFetchStatus.success,
          user: fetchedUser,
        );
      } else {
        if (kDebugMode) {
          debugPrint('==================== [USER REPO: FETCH USER RESPONSE] ====================');
          debugPrint('Status: User document does not exist in Firestore');
          debugPrint('==========================================================================');
        }
        return UserFetchResult(
          status: UserFetchStatus.missingDocument,
          user: buildFallbackUserFromAuth(authUser),
          message: 'Profile document not found yet. Tap Setup Profile to save your details.',
        );
      }
    } on UserFetchException {
      rethrow;
    } on TimeoutException {
      throw const UserFetchException(
        type: UserFetchErrorType.timeout,
        message: 'Fetching profile timed out. Please check your connection and retry.',
      );
    } on SocketException {
      throw const UserFetchException(
        type: UserFetchErrorType.noInternet,
        message: 'No internet connection. Please check your network and retry.',
      );
    } on FirebaseException catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [USER REPO: FETCH USER FIREBASE ERROR] ====================');
        debugPrint('Code: ${e.code} | Message: ${e.message}');
        debugPrint('================================================================================');
      }
      switch (e.code) {
        case 'permission-denied':
          throw const UserFetchException(
            type: UserFetchErrorType.permissionDenied,
            message: 'You do not have permission to access this user profile.',
          );
        case 'unauthenticated':
          throw const UserFetchException(
            type: UserFetchErrorType.sessionExpired,
            message: 'Your authentication session has expired. Please sign in again.',
          );
        case 'not-found':
          return UserFetchResult(
            status: UserFetchStatus.missingDocument,
            user: buildFallbackUserFromAuth(authUser),
            message: 'Profile document not found yet. Tap Setup Profile to save your details.',
          );
        case 'deadline-exceeded':
          throw const UserFetchException(
            type: UserFetchErrorType.timeout,
            message: 'Request timed out while loading your profile. Please retry.',
          );
        case 'unavailable':
        case 'network-request-failed':
          throw const UserFetchException(
            type: UserFetchErrorType.unavailable,
            message: 'Firestore service is temporarily unavailable. Please try again.',
          );
        default:
          throw UserFetchException(
            type: UserFetchErrorType.unknown,
            message: 'Failed to fetch user data: ${e.message ?? 'Unknown Firebase error.'}',
          );
      }
    } on PlatformException catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [USER REPO: FETCH USER PLATFORM ERROR] ====================');
        debugPrint('Error: ${e.message}');
        debugPrint('================================================================================');
      }
      throw UserFetchException(
        type: UserFetchErrorType.unknown,
        message: 'Platform error occurred: ${e.message ?? 'Unknown platform issue.'}',
      );
    } on FormatException {
      throw const UserFetchException(
        type: UserFetchErrorType.invalidData,
        message: 'Invalid profile data format received from server.',
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [USER REPO: FETCH USER UNEXPECTED ERROR] ====================');
        debugPrint('Error: $e');
        debugPrint('==================================================================================');
      }
      throw const UserFetchException(
        type: UserFetchErrorType.unknown,
        message: 'Unexpected error occurred while fetching user data. Please try again.',
      );
    }
  }

  bool _isEmptyUserPayload(UserModel model) {
    return model.firstName.trim().isEmpty &&
        model.lastName.trim().isEmpty &&
        model.username.trim().isEmpty &&
        model.email.trim().isEmpty;
  }

  /// Function to fetch user details based on user ID.
  Future<UserModel> fetchUserDetails() async {
    final result = await fetchUserDetailsWithStatus();
    return result.user;
  }

  /// Update userdata in firebase
  Future<void> updateUserDetails(UserModel updatedUser) async {
    if (kDebugMode) {
      debugPrint('==================== [USER REPO: UPDATE USER REQUEST] ====================');
      debugPrint('Collection: Users | DocId: ${updatedUser.id}');
      debugPrint('Payload: ${updatedUser.toJson()}');
      debugPrint('Timestamp: ${DateTime.now().toIso8601String()}');
      debugPrint('==========================================================================');
    }
    try {
      await _db.collection("Users").doc(updatedUser.id).update(updatedUser.toJson());
      if (kDebugMode) {
        debugPrint('==================== [USER REPO: UPDATE USER RESPONSE] ====================');
        debugPrint('Status: Success - User updated in Firestore');
        debugPrint('User ID: ${updatedUser.id}');
        debugPrint('===========================================================================');
      }
    } on FirebaseException catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [USER REPO: UPDATE USER FIREBASE ERROR] ====================');
        debugPrint('Code: ${e.code} | Message: ${e.message}');
        debugPrint('=================================================================================');
      }
      // Handle specific Firebase Firestore errors
      switch (e.code) {
        case 'permission-denied':
          throw 'You do not have permission to update this data.';
        case 'unavailable':
          throw 'Firestore service is temporarily unavailable. Please try again later.';
        default:
          throw 'Failed to update user data: ${e.message ?? 'Unknown Firebase error.'}';
      }
    } on PlatformException catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [USER REPO: UPDATE USER PLATFORM ERROR] ====================');
        debugPrint('Error: ${e.message}');
        debugPrint('=================================================================================');
      }
      throw 'Platform error occurred: ${e.message ?? 'Unknown platform issue.'}';
    } on FormatException {
      throw 'Invalid data format. Please check your input and try again.';
    } catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [USER REPO: UPDATE USER UNEXPECTED ERROR] ====================');
        debugPrint('Error: $e');
        debugPrint('===================================================================================');
      }
      throw 'Unexpected error occurred while updating user data. Please try again.';
    }
  }

  /// Update any single field in users collection
  Future<void> updateSingleField(Map<String, dynamic> json) async {
    final uid = _currentAuthUser?.uid;
    if (uid == null || uid.isEmpty) {
      throw 'User is not authenticated. Cannot update field.';
    }
    if (kDebugMode) {
      debugPrint('==================== [USER REPO: UPDATE FIELD REQUEST] ====================');
      debugPrint('Collection: Users | DocId: $uid');
      debugPrint('Payload: $json');
      debugPrint('Timestamp: ${DateTime.now().toIso8601String()}');
      debugPrint('==========================================================================');
    }
    try {
      await _db.collection("Users").doc(uid).update(json);
      if (kDebugMode) {
        debugPrint('==================== [USER REPO: UPDATE FIELD RESPONSE] ====================');
        debugPrint('Status: Success - Field updated in Firestore');
        debugPrint('============================================================================');
      }
    } on FirebaseException catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [USER REPO: UPDATE FIELD FIREBASE ERROR] ====================');
        debugPrint('Code: ${e.code} | Message: ${e.message}');
        debugPrint('==================================================================================');
      }
      // Handle specific Firebase Firestore errors
      switch (e.code) {
        case 'permission-denied':
          throw 'You do not have permission to update this data.';
        case 'unavailable':
          throw 'Firestore service is temporarily unavailable. Please try again later.';
        default:
          throw 'Failed to update user data: ${e.message ?? 'Unknown Firebase error.'}';
      }
    } on PlatformException catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [USER REPO: UPDATE FIELD PLATFORM ERROR] ====================');
        debugPrint('Error: ${e.message}');
        debugPrint('==================================================================================');
      }
      throw 'Platform error occurred: ${e.message ?? 'Unknown platform issue.'}';
    } on FormatException {
      throw 'Invalid data format. Please check your input and try again.';
    } catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [USER REPO: UPDATE FIELD UNEXPECTED ERROR] ====================');
        debugPrint('Error: $e');
        debugPrint('====================================================================================');
      }
      throw 'Unexpected error occurred while updating user data. Please try again.';
    }
  }

  /// Update any single field in users collection
  Future<void> removeUserRecord(String userId) async {
    if (kDebugMode) {
      debugPrint('==================== [USER REPO: REMOVE USER REQUEST] ====================');
      debugPrint('Collection: Users | DocId: $userId');
      debugPrint('Timestamp: ${DateTime.now().toIso8601String()}');
      debugPrint('==========================================================================');
    }
    try {
      await _db.collection("Users").doc(userId).delete();
      if (kDebugMode) {
        debugPrint('==================== [USER REPO: REMOVE USER RESPONSE] ====================');
        debugPrint('Status: Success - User record removed from Firestore');
        debugPrint('User ID: $userId');
        debugPrint('===========================================================================');
      }
    } on FirebaseException catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [USER REPO: REMOVE USER FIREBASE ERROR] ====================');
        debugPrint('Code: ${e.code} | Message: ${e.message}');
        debugPrint('=================================================================================');
      }
      // Handle specific Firebase Firestore errors
      switch (e.code) {
        case 'permission-denied':
          throw 'You do not have permission to delete this data.';
        case 'unavailable':
          throw 'Firestore service is temporarily unavailable. Please try again later.';
        default:
          throw 'Failed to delete user data: ${e.message ?? 'Unknown Firebase error.'}';
      }
    } on PlatformException catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [USER REPO: REMOVE USER PLATFORM ERROR] ====================');
        debugPrint('Error: ${e.message}');
        debugPrint('=================================================================================');
      }
      throw 'Platform error occurred: ${e.message ?? 'Unknown platform issue.'}';
    } on FormatException {
      throw 'Invalid data format. Please check your input and try again.';
    } catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [USER REPO: REMOVE USER UNEXPECTED ERROR] ====================');
        debugPrint('Error: $e');
        debugPrint('===================================================================================');
      }
      throw 'Unexpected error occurred while saving user data. Please try again.';
    }
  }

}
