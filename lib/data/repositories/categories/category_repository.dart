import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecom/features/shop/models/category_model.dart';
import 'package:ecom/utils/exceptions/firebase_exceptions.dart';
import 'package:ecom/utils/exceptions/platform_exceptions.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class CategoryRepository extends GetxController {
  static CategoryRepository get instance => Get.find();

  /// Varibles
  final _db = FirebaseFirestore.instance;

  /// Get all categories
  Future<List<CategoryModel>> getAllCategories() async {
    try {
      if (kDebugMode) {
        debugPrint(
          '==================== [CATEGORY REPO: GET ALL REQUEST] ====================',
        );
        debugPrint('Collection: Categories');
      }

      final snapshot = await _db.collection('Categories').get();

      if (kDebugMode) {
        debugPrint(
          '==================== [CATEGORY REPO: GET ALL RESPONSE] ====================',
        );
        debugPrint('Documents Count: ${snapshot.docs.length}');
        for (final doc in snapshot.docs) {
          debugPrint('Doc ID: ${doc.id} | Raw Data: ${doc.data()}');
        }
        debugPrint(
          '===========================================================================',
        );
      }

      final list = snapshot.docs
          .map((document) => CategoryModel.fromSnapshot(document))
          .toList();
      return list;
    } on FirebaseException catch (e) {
      if (kDebugMode) {
        debugPrint(
          '==================== [CATEGORY REPO: FIREBASE ERROR] ====================',
        );
        debugPrint('Code: ${e.code} | Message: ${e.message}');
        debugPrint(
          '=========================================================================',
        );
      }
      throw AppFirebaseException(e.code).message;
    } on PlatformException catch (e) {
      if (kDebugMode) {
        debugPrint(
          '==================== [CATEGORY REPO: PLATFORM ERROR] ====================',
        );
        debugPrint('Code: ${e.code} | Message: ${e.message}');
        debugPrint(
          '=========================================================================',
        );
      }
      throw AppPlatformException(e.code).message;
    } catch (e) {
      if (kDebugMode) {
        debugPrint(
          '==================== [CATEGORY REPO: UNEXPECTED ERROR] ====================',
        );
        debugPrint('Error: $e');
        debugPrint(
          '===========================================================================',
        );
      }
      throw 'Something went wrong. Please try again.';
    }
  }

  /// Get Sub categories
  Future<List<CategoryModel>> getSubCategories(String categoryId) async {
    try {
      final snapshot = await _db
          .collection('Categories')
          .where('ParentId', isEqualTo: categoryId)
          .get();
      final result = snapshot.docs
          .map((e) => CategoryModel.fromSnapshot(e))
          .toList();
      return result;
      
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      throw 'Something went wrong. Please try again.';
    }
  }

  /// Upload Categories to the Cloud Firebase
  Future<void> uploadDummyData(List<CategoryModel> categories) async {
    try {
      final batch = _db.batch();
      for (final category in categories) {
        final docRef = _db.collection('Categories').doc(category.id);
        batch.set(docRef, category.toJson());
      }
      await batch.commit();
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      throw 'Something went wrong. Please try again.';
    }
  }
}
