import 'package:ecom/data/repositories/product/product_repository.dart';
import 'package:ecom/features/shop/models/product_model.dart';
import 'package:ecom/utils/popups/loaders.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class ProductController extends GetxController {
  static ProductController get instance => Get.find();

  final isLoading = false.obs;
  final productRepository = Get.put(ProductRepository());
  RxList<ProductModel> featuredProducts = <ProductModel>[].obs;

  @override
  void onInit() {
    fetchFeaturedProducts();
    super.onInit();
  }

  Future<void> fetchFeaturedProducts() async {
    try {
      if (kDebugMode) {
        debugPrint(
          '==================== [PRODUCT CONTROLLER - FETCH REQUEST] ====================',
        );
        debugPrint('Starting fetchFeaturedProducts()...');
      }

      // Show loader while loading products
      isLoading.value = true;

      // Fetch featured products from repository
      final products = await productRepository.getFeaturedProducts();

      // Assign products
      featuredProducts.assignAll(products);

      if (kDebugMode) {
        debugPrint(
          '==================== [PRODUCT CONTROLLER - FETCH RESPONSE] ====================',
        );
        debugPrint('Featured Products Count: ${featuredProducts.length}');
        for (final product in featuredProducts) {
          debugPrint(
            ' -> ID: ${product.id} | Title: "${product.title}" | '
            'Price: ${product.price} | SalePrice: ${product.salePrice} | '
            'IsFeatured: ${product.isFeatured} | Thumbnail: ${product.thumbnail}',
          );
        }
        debugPrint(
          '===============================================================================',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint(
          '==================== [PRODUCT CONTROLLER - FETCH ERROR] ====================',
        );
        debugPrint('Error: $e');
        debugPrint(
          '============================================================================',
        );
      }
      AppLoaders.errorSnackBar(title: 'Oh Snap!', message: e.toString());
    } finally {
      isLoading.value = false;
      if (kDebugMode) {
        debugPrint(
          '[PRODUCT CONTROLLER] fetchFeaturedProducts() completed. isLoading = ${isLoading.value}',
        );
      }
    }
  }
}
