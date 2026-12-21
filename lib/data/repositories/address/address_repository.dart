import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecom/data/repositories/authentication/authentication_repository.dart';
import 'package:ecom/features/personalization/models/address_model.dart';
import 'package:ecom/utils/exceptions/firebase_exceptions.dart';
import 'package:ecom/utils/exceptions/platform_exceptions.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class AddressRepository extends GetxController {
  static AddressRepository get instance => Get.find();

  static const Duration requestTimeout = Duration(seconds: 12);

  final _db = FirebaseFirestore.instance;

  /// Fetch all addresses for the currently authenticated user.
  Future<List<AddressModel>> fetchUserAddresses() async {
    try {
      final userId = AuthenticationRepository.instance.authUser?.uid ?? '';
      if (userId.isEmpty) {
        throw 'Unable to find user information. Try again in few minutes.';
      }

      final result = await _db
          .collection('Users')
          .doc(userId)
          .collection('Addresses')
          .get()
          .timeout(requestTimeout);

      return result.docs
          .map(
            (documentSnapshot) =>
                AddressModel.fromDocumentSnapshot(documentSnapshot),
          )
          .toList();
    } on String {
      rethrow;
    } on TimeoutException {
      throw 'Request timed out. Please check your internet connection and try again.';
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      throw 'Something went wrong while fetching Address Information. Try again later';
    }
  }

  /// Update the "SelectedAddress" field for a specific address.
  Future<void> updateSelectedField(String addressId, bool selected) async {
    try {
      final userId = AuthenticationRepository.instance.authUser?.uid ?? '';
      if (userId.isEmpty) {
        throw 'Unable to find user information. Try again in few minutes.';
      }

      await _db
          .collection('Users')
          .doc(userId)
          .collection('Addresses')
          .doc(addressId)
          .update({'SelectedAddress': selected})
          .timeout(requestTimeout);
    } on String {
      rethrow;
    } on TimeoutException {
      throw 'Request timed out. Please check your internet connection and try again.';
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      throw 'Unable to update your address selection. Try again later';
    }
  }

  /// Store a new user address in Firestore and return its document ID.
  Future<String> addAddress(AddressModel address) async {
    try {
      final userId = AuthenticationRepository.instance.authUser?.uid ?? '';
      if (userId.isEmpty) {
        throw 'Unable to find user information. Try again in few minutes.';
      }

      final currentAddress = await _db
          .collection('Users')
          .doc(userId)
          .collection('Addresses')
          .add(address.toJson())
          .timeout(requestTimeout);
      return currentAddress.id;
    } on String {
      rethrow;
    } on TimeoutException {
      throw 'Saving address timed out. Please check your internet connection and try again.';
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      throw 'Something went wrong while saving Address Information. Try again later';
    }
  }
}
