import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecom/features/shop/models/banner_model.dart';
import 'package:ecom/utils/exceptions/firebase_exceptions.dart';
import 'package:ecom/utils/exceptions/platform_exceptions.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class BannerRepository extends GetxController {
  static BannerRepository get instance => Get.find();

  /// Variables
  final _db = FirebaseFirestore.instance;

  /// Get all active banners from Firestore
  Future<List<BannerModel>> fetchBanners() async {
    try {
      if (kDebugMode) {
        debugPrint('==================== [BANNER REPO: GET ALL REQUEST] ====================');
        debugPrint('Collection: Banners | Filter: Active == true');
      }

      final snapshot = await _db
          .collection('Banners')
          .where('Active', isEqualTo: true)
          .get();

      if (kDebugMode) {
        debugPrint('==================== [BANNER REPO: GET ALL RESPONSE] ====================');
        debugPrint('Documents Count: ${snapshot.docs.length}');
        for (final doc in snapshot.docs) {
          debugPrint('Doc ID: ${doc.id} | Raw Data: ${doc.data()}');
        }
        debugPrint('=========================================================================');
      }

      final list = snapshot.docs
          .map((document) => BannerModel.fromSnapshot(document))
          .toList();
      return list;
    } on FirebaseException catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [BANNER REPO: FIREBASE ERROR] ====================');
        debugPrint('Code: ${e.code} | Message: ${e.message}');
        debugPrint('=======================================================================');
      }
      throw AppFirebaseException(e.code).message;
    } on PlatformException catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [BANNER REPO: PLATFORM ERROR] ====================');
        debugPrint('Code: ${e.code} | Message: ${e.message}');
        debugPrint('=======================================================================');
      }
      throw AppPlatformException(e.code).message;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [BANNER REPO: UNEXPECTED ERROR] ====================');
        debugPrint('Error: $e');
        debugPrint('=========================================================================');
      }
      throw 'Something went wrong. Please try again.';
    }
  }
}
