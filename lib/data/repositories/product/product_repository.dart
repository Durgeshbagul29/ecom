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

  /// Get favourite products from Firestore using document IDs
  Future<List<ProductModel>> getFavouriteProducts(List<String> productIds) async {
    try {
      final uniqueIds = productIds
          .map((id) => id.trim())
          .where((id) => id.isNotEmpty)
          .toSet()
          .toList();

      if (uniqueIds.isEmpty) return [];

      if (kDebugMode) {
        debugPrint(
          '==================== [PRODUCT REPO: GET FAVOURITES REQUEST] ====================',
        );
        debugPrint('Product IDs Count: ${uniqueIds.length} | IDs: $uniqueIds');
      }

      final productsById = <String, ProductModel>{};

      // Query Products in chunks of 30 to respect Firestore's whereIn limit
      for (var i = 0; i < uniqueIds.length; i += 30) {
        final end = i + 30 > uniqueIds.length ? uniqueIds.length : i + 30;
        final chunk = uniqueIds.sublist(i, end);

        final snapshot = await _db
            .collection('Products')
            .where(FieldPath.documentId, whereIn: chunk)
            .get();

        for (final doc in snapshot.docs) {
          productsById[doc.id] = ProductModel.fromSnapshot(doc);
        }
      }

      final products = uniqueIds
          .map((id) => productsById[id])
          .whereType<ProductModel>()
          .toList();

      if (kDebugMode) {
        debugPrint(
          '==================== [PRODUCT REPO: GET FAVOURITES RESPONSE] ====================',
        );
        debugPrint('Fetched Products Count: ${products.length}');
        debugPrint(
          '=================================================================================',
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

  /// Get Category or Sub-Category Products
  Future<List<ProductModel>> getProductsForCategory({
    required String categoryId,
    int limit = 4,
  }) async {
    try {
      final trimmedCategoryId = categoryId.trim();

      // Query to get all documents where categoryId matches the provided categoryId
      final query = _db
          .collection('ProductCategory')
          .where('categoryId', isEqualTo: trimmedCategoryId);
      final productCategoryQuery = limit == -1
          ? await query.get()
          : await query.limit(limit).get();

      // Extract unique, non-empty productIds from the documents
      final productIds = productCategoryQuery.docs
          .map((doc) => doc.data()['productId']?.toString().trim() ?? '')
          .where((id) => id.isNotEmpty)
          .toSet()
          .toList();

      // Query Products in chunks of 30 to respect Firestore's whereIn limit
      final products = <ProductModel>[];
      final productDocs = kDebugMode
          ? <QueryDocumentSnapshot<Map<String, dynamic>>>[]
          : null;

      for (var i = 0; i < productIds.length; i += 30) {
        final end = i + 30 > productIds.length ? productIds.length : i + 30;
        final chunk = productIds.sublist(i, end);

        final productsQuery = await _db
            .collection('Products')
            .where(FieldPath.documentId, whereIn: chunk)
            .get();

        products.addAll(productsQuery.docs.map(ProductModel.fromSnapshot));
        productDocs?.addAll(productsQuery.docs);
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
