import 'package:ecom/data/repositories/banner/banner_repository.dart';
import 'package:ecom/features/shop/models/banner_model.dart';
import 'package:ecom/utils/popups/loaders.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class BannerController extends GetxController {
  static BannerController get instance => Get.isRegistered<BannerController>()
      ? Get.find<BannerController>()
      : Get.put<BannerController>(BannerController());

  /// Variables
  final carouselCurrentIndex = 0.obs;
  final isLoading = false.obs;
  final _bannerRepository = Get.put(BannerRepository());
  final RxList<BannerModel> banners = <BannerModel>[].obs;

  @override
  void onInit() {
    fetchBanners();
    super.onInit();
  }

  /// Update Page Navigation Dots
  void updatePageIndicator(int index) {
    carouselCurrentIndex.value = index;
  }

  /// Fetch Banners
  Future<void> fetchBanners() async {
    try {
      if (kDebugMode) {
        debugPrint(
          '==================== [BANNER CONTROLLER - FETCH REQUEST] ====================',
        );
        debugPrint('Starting fetchBanners()...');
      }

      // Show loader while loading banners
      isLoading.value = true;

      // Fetch banners from data source
      final fetchedBanners = await _bannerRepository.fetchBanners();

      // Update the banners list and reset indicator
      banners.assignAll(fetchedBanners);
      carouselCurrentIndex.value = 0;

      if (kDebugMode) {
        debugPrint(
          '==================== [BANNER CONTROLLER - FETCH RESPONSE] ====================',
        );
        debugPrint('Active Banners Count: ${banners.length}');
        for (final banner in banners) {
          debugPrint(
            ' -> ID: ${banner.id} | Active: ${banner.active} | '
            'TargetScreen: "${banner.targetScreen}" | ImageUrl: ${banner.imageUrl}',
          );
        }
        debugPrint(
          '==============================================================================',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint(
          '==================== [BANNER CONTROLLER - FETCH ERROR] ====================',
        );
        debugPrint('Error: $e');
        debugPrint(
          '===========================================================================',
        );
      }
      AppLoaders.errorSnackBar(title: 'Oh Snap!', message: e.toString());
    } finally {
      // Remove loader regardless of success or failure
      isLoading.value = false;
      if (kDebugMode) {
        debugPrint(
          '[BANNER CONTROLLER] fetchBanners() completed. isLoading = ${isLoading.value}',
        );
      }
    }
  }
}
