import 'package:ecom/data/repositories/product/product_repository.dart';
import 'package:ecom/features/shop/models/product_model.dart';
import 'package:ecom/utils/constants/enums.dart';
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

/// fetch the featured products from Firestore Databaseetch 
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

  /// fetch all featured products from Firestore Databaseetch 
  Future<List<ProductModel>> fetchAllFeaturedProducts() async {
    try {
      if (kDebugMode) {
        debugPrint(
          '==================== [PRODUCT CONTROLLER - FETCH REQUEST] ====================',
        );
        debugPrint('Starting fetchFeaturedProducts()...');
      }

      // Fetch featured products from repository
      final products = await productRepository.getFeaturedProducts();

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
      return products;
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
      return [];
    } 
  }

  
  /// Returns true when the product is a single (non-variable) product.
  bool isSingleProduct(ProductModel product) {
    return product.productType == ProductType.single.name ||
        product.productType == ProductType.single.toString();
  }

  /// Get the product price or price range for variations.
  String getProductPrice(ProductModel product) {
    double smallestPrice = double.infinity;
    double largestPrice = 0.0;

    // If no variations exist, return the simple price or sale price
    if (isSingleProduct(product) ||
        product.productVariations == null ||
        product.productVariations!.isEmpty) {
      return formatPrice(
        product.salePrice > 0 ? product.salePrice : product.price,
      );
    } else {
      // Calculate the smallest and largest prices among variations
      for (var variation in product.productVariations!) {
        // Determine the price to consider (sale price if available, otherwise regular price)
        double priceToConsider =
            variation.salePrice > 0.0 ? variation.salePrice : variation.price;

        // Update smallest and largest prices
        if (priceToConsider < smallestPrice) {
          smallestPrice = priceToConsider;
        }

        if (priceToConsider > largestPrice) {
          largestPrice = priceToConsider;
        }
      }

      // If smallest and largest prices are the same, return a single price
      if (smallestPrice.isEqual(largestPrice)) {
        return formatPrice(largestPrice);
      } else {
        // Otherwise, return a price range
        return '${formatPrice(smallestPrice)} - ₹${formatPrice(largestPrice)}';
      }
    }
  }

  /// Formats a numeric price without trailing `.00` for whole numbers.
  String formatPrice(double value) {
    return value % 1 == 0 ? value.toStringAsFixed(0) : value.toStringAsFixed(2);
  }

  /// -- Calculate Discount Percentage
  String? calculateSalePercentage(double originalPrice, double? salePrice) {
    if (salePrice == null || salePrice <= 0.0) return null;
    if (originalPrice <= 0 || salePrice >= originalPrice) return null;

    double percentage = ((originalPrice - salePrice) / originalPrice) * 100;
    return percentage.toStringAsFixed(0);
  }

  /// -- Check Product Stock Status
  String getProductStockStatus(int stock) {
    return stock > 0 ? 'In Stock' : 'Out of Stock';
  }
}
