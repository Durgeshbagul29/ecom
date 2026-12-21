import 'package:ecom/data/repositories/categories/category_repository.dart';
import 'package:ecom/data/repositories/product/product_repository.dart';
import 'package:ecom/features/shop/models/category_model.dart';
import 'package:ecom/features/shop/models/product_model.dart';
import 'package:ecom/utils/popups/loaders.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class CategoryController extends GetxController {
  static CategoryController get instance => Get.find();

  final isLoading = false.obs;
  final _categoryRepository = Get.put(CategoryRepository());
  RxList<CategoryModel> allCategories = <CategoryModel>[].obs;
  RxList<CategoryModel> featuredCategories = <CategoryModel>[].obs;

  @override
  void onInit() {
    fetchCategories();
    super.onInit();
  }

  /// Load categories data
  Future<void> fetchCategories() async {
    try {
      if (kDebugMode) {
        debugPrint('==================== [CATEGORY CONTROLLER - FETCH REQUEST] ====================');
        debugPrint('Starting fetchCategories()...');
      }

      // Shows loaders while loading categories
      isLoading.value = true;

      // Fetch categories from data source (Firestore, API, etc.)
      final categories = await _categoryRepository.getAllCategories();

      // Update the categories list
      allCategories.assignAll(categories);

      // Filter feactured categories
      featuredCategories.assignAll(
        allCategories.where(
          (category) => category.isFeatured && category.parentId.isEmpty,
        ),
      );

      if (kDebugMode) {
        debugPrint('==================== [CATEGORY CONTROLLER - FETCH RESPONSE] ====================');
        debugPrint('All Categories Count: ${allCategories.length}');
        debugPrint('Featured Categories Count (isFeatured && parentId.isEmpty): ${featuredCategories.length}');
        for (final category in allCategories) {
          debugPrint(
            ' -> ID: ${category.id} | Name: ${category.name} | '
            'IsFeatured: ${category.isFeatured} | ParentId: "${category.parentId}" | '
            'Image: ${category.image}',
          );
        }
        debugPrint('================================================================================');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('==================== [CATEGORY CONTROLLER - FETCH ERROR] ====================');
        debugPrint('Error: $e');
        debugPrint('=============================================================================');
      }
      AppLoaders.errorSnackBar(title: 'Oh Snap!', message: e.toString());
    } finally {
      // Remove loaders regardless of success or failure
      isLoading.value = false;
      if (kDebugMode) {
        debugPrint('[CATEGORY CONTROLLER] fetchCategories() completed. isLoading = ${isLoading.value}');
      }
    }
  }

  /// Load selected categories data
  Future<List<CategoryModel>> getSubCategories(String categoryId) async {
    try {
      final subCategories = await _categoryRepository.getSubCategories(categoryId);
      return subCategories;
    } catch (e) {
      AppLoaders.errorSnackBar(title: 'Oh Snap!', message: e.toString());
      return [];
    }
  }

  /// Get Category or Sub-Category Products
  Future<List<ProductModel>> getCategoryProducts({required String categoryId, int limit = 4}) async {
    // Fetch limited (4) products against each SubCategory
    final products = await ProductRepository.instance.getProductsForCategory(categoryId: categoryId, limit: limit);
    return products; 
  }
}
