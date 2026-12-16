import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecom/features/shop/models/product_model.dart';
import 'package:ecom/utils/exceptions/firebase_exceptions.dart';
import 'package:ecom/utils/exceptions/platform_exceptions.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class ProductRepository extends GetxController {
  static ProductRepository get instance => Get.find();

  final _db = FirebaseFirestore.instance;

  /// Get limited featured products from Firestore
  Future<List<ProductModel>> getFeaturedProducts() async {
    try {
      if (kDebugMode) {
        debugPrint(
          '==================== [PRODUCT REPO: GET FEATURED REQUEST] ====================',
        );
        debugPrint('Collection: Products | Filter: IsFeatured == true | Limit: 6');
      }

      final snapshot = await _db
          .collection('Products')
          .where('IsFeatured', isEqualTo: true)
          .limit(6)
          .get();

      if (kDebugMode) {
        debugPrint(
          '==================== [PRODUCT REPO: GET FEATURED RESPONSE] ====================',
        );
        debugPrint('Documents Count: ${snapshot.docs.length}');
        for (final doc in snapshot.docs) {
          debugPrint('Doc ID: ${doc.id} | Raw Data: ${doc.data()}');
        }
        debugPrint(
          '===============================================================================',
        );
      }

      return snapshot.docs
          .map((e) => ProductModel.fromSnapshot(e))
          .toList();
    } on FirebaseException catch (e) {
      if (kDebugMode) {
        debugPrint(
          '==================== [PRODUCT REPO: FIREBASE ERROR] ====================',
        );
        debugPrint('Code: ${e.code} | Message: ${e.message}');
        debugPrint(
          '========================================================================',
        );
      }
      throw AppFirebaseException(e.code).message;
    } on PlatformException catch (e) {
      if (kDebugMode) {
        debugPrint(
          '==================== [PRODUCT REPO: PLATFORM ERROR] ====================',
        );
        debugPrint('Code: ${e.code} | Message: ${e.message}');
        debugPrint(
          '========================================================================',
        );
      }
      throw AppPlatformException(e.code).message;
    } catch (e) {
      if (kDebugMode) {
        debugPrint(
          '==================== [PRODUCT REPO: UNEXPECTED ERROR] ====================',
        );
        debugPrint('Error: $e');
        debugPrint(
          '==========================================================================',
        );
      }
      throw 'Something went wrong. Please try again.';
    }
  }
}
