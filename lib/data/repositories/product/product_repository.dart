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
        debugPrint(
          'Collection: Products | Filter: IsFeatured == true | Limit: 6',
        );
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

      return snapshot.docs.map((e) => ProductModel.fromSnapshot(e)).toList();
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

  /// Get Products based on the Query
  Future<List<ProductModel>> fetchProductsByQuery(Query query) async {
    try {
      if (kDebugMode) {
        debugPrint(
          '==================== [PRODUCT REPO: FETCH BY QUERY REQUEST] ====================',
        );
        debugPrint('Query Parameters: ${query.parameters}');
      }

      final querySnapshot = await query.get();
      final List<ProductModel> productList = querySnapshot.docs
          .map((doc) => ProductModel.fromQuerySnapshot(doc))
          .toList();

      if (kDebugMode) {
        debugPrint(
          '==================== [PRODUCT REPO: FETCH BY QUERY RESPONSE] ====================',
        );
        debugPrint('Documents Count: ${querySnapshot.docs.length}');
        for (final doc in querySnapshot.docs) {
          debugPrint('Doc ID: ${doc.id} | Raw Data: ${doc.data()}');
        }
        debugPrint(
          '=================================================================================',
        );
      }

      return productList;
    } on FirebaseException catch (e) {
      _logError('FIREBASE ERROR', 'Code: ${e.code} | Message: ${e.message}');
      throw AppFirebaseException(e.code).message;
    } on PlatformException catch (e) {
      _logError('PLATFORM ERROR', 'Code: ${e.code} | Message: ${e.message}');
      throw AppPlatformException(e.code).message;
    } catch (e) {
      _logError('UNEXPECTED ERROR', 'Error: $e');
      throw 'Something went wrong. Please try again.';
    }
  }

  /// Get All featured products from Firestore
  Future<List<ProductModel>> getAllFeaturedProducts() async {
    try {
      if (kDebugMode) {
        debugPrint(
          '==================== [PRODUCT REPO: GET ALL FEATURED REQUEST] ====================',
        );
        debugPrint('Collection: Products | Filter: IsFeatured == true');
      }

      final snapshot = await _db
          .collection('Products')
          .where('IsFeatured', isEqualTo: true)
          .get();

      if (kDebugMode) {
        debugPrint(
          '==================== [PRODUCT REPO: GET ALL FEATURED RESPONSE] ====================',
        );
        debugPrint('Documents Count: ${snapshot.docs.length}');
        for (final doc in snapshot.docs) {
          debugPrint('Doc ID: ${doc.id} | Raw Data: ${doc.data()}');
        }
        debugPrint(
          '===================================================================================',
        );
      }

      return snapshot.docs.map((e) => ProductModel.fromSnapshot(e)).toList();
    } on FirebaseException catch (e) {
      _logError('FIREBASE ERROR', 'Code: ${e.code} | Message: ${e.message}');
      throw AppFirebaseException(e.code).message;
    } on PlatformException catch (e) {
      _logError('PLATFORM ERROR', 'Code: ${e.code} | Message: ${e.message}');
      throw AppPlatformException(e.code).message;
    } catch (e) {
      _logError('UNEXPECTED ERROR', 'Error: $e');
      throw 'Something went wrong. Please try again.';
    }
  }

  void _logError(String type, String details) {
    if (!kDebugMode) return;
    debugPrint(
      '==================== [PRODUCT REPO: $type] ====================',
    );
    debugPrint(details);
    debugPrint(
      '========================================================================',
    );
  }

  /// Get specific brand products...
  Future<List<ProductModel>> getBrandProducts({
    required String brandId,
    int limit = -1,
  }) async {
    try {
      if (kDebugMode) {
        debugPrint(
          '==================== [PRODUCT REPO: GET ALL BRAND PRODUCTS] ====================',
        );
      }

      final querySnapshot = limit == -1
          ? await _db
                .collection('Products')
                .where('Brand.Id', isEqualTo: brandId)
                .get()
          : await _db
                .collection('Products')
                .where('Brand.Id', isEqualTo: brandId)
                .limit(limit)
                .get();

      final products = querySnapshot.docs
          .map((pro) => ProductModel.fromSnapshot(pro))
          .toList();

      if (kDebugMode) {
        debugPrint(
          '==================== [PRODUCT REPO: GET ALL  BRAND PRODUCTS RESPONSE] ====================',
        );
        debugPrint('Documents Count: ${querySnapshot.docs.length}');
        for (final doc in querySnapshot.docs) {
          debugPrint('Doc ID: ${doc.id} | Raw Data: ${doc.data()}');
        }
        debugPrint(
          '===================================================================================',
        );
      }

      return products;
      
    } on FirebaseException catch (e) {
      _logError('FIREBASE ERROR', 'Code: ${e.code} | Message: ${e.message}');
      throw AppFirebaseException(e.code).message;
    } on PlatformException catch (e) {
      _logError('PLATFORM ERROR', 'Code: ${e.code} | Message: ${e.message}');
      throw AppPlatformException(e.code).message;
    } catch (e) {
      _logError('UNEXPECTED ERROR', 'Error: $e');
      throw 'Something went wrong. Please try again.';
    }
  }
}
