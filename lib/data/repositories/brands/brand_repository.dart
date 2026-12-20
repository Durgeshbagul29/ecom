import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecom/features/shop/models/brand_model.dart';
import 'package:ecom/utils/exceptions/firebase_exceptions.dart';
import 'package:ecom/utils/exceptions/format_exceptions.dart';
import 'package:ecom/utils/exceptions/platform_exceptions.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class BrandRepository extends GetxController {
  static BrandRepository get instance => Get.find();

  // Variable
  final _db = FirebaseFirestore.instance;

  /// Get All Brands
  Future<List<BrandModel>> getAllBrands() async {
    try {
      final snapshot = await _db.collection('Brands').get();
      final result = snapshot.docs
          .map((e) => BrandModel.fromSnapshot(e))
          .toList();
      return result;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } on FormatException catch (_) {
      throw const AppFormatException();
    } catch (e) {
      throw 'Something went wrong while fetching Brands';
    }
  }

  /// Get Brands For category
  Future<List<BrandModel>> getBrandsForCategory(String categoryId) async {
    try {
      final trimmedCategoryId = categoryId.trim();
      if (trimmedCategoryId.isEmpty) return [];

      // Query to get all documents where categoryId matches the provided categoryId.
      QuerySnapshot brandCategoryQuery = await _db
          .collection('BrandCategory')
          .where('categoryId', isEqualTo: trimmedCategoryId)
          .get();

      // Extract unique, non-empty brandIds from the documents
      final brandIds = brandCategoryQuery.docs
          .map(
            (doc) =>
                (doc.data() as Map<String, dynamic>)['brandId']
                    ?.toString()
                    .trim() ??
                '',
          )
          .where((id) => id.isNotEmpty)
          .toSet()
          .toList();

      if (brandIds.isEmpty) return [];

      // Query to get all documents where the brandId is in the list of brandId, FieldPath.documentId to query documents in Collection.
      final brandsQuery = await _db
          .collection('Brands')
          .where(FieldPath.documentId, whereIn: brandIds.take(30).toList())
          .limit(2)
          .get();

      // Extract brand names or other relevant data from documents
      final brands = brandsQuery.docs
          .map((doc) => BrandModel.fromSnapshot(doc))
          .toList();

      return brands;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } on FormatException catch (_) {
      throw const AppFormatException();
    } catch (e) {
      throw 'Something went wrong while fetching Brands';
    }
  }
}
