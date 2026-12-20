import 'package:ecom/data/repositories/brands/brand_repository.dart';
import 'package:ecom/data/repositories/product/product_repository.dart';
import 'package:ecom/features/shop/models/brand_model.dart';
import 'package:ecom/features/shop/models/product_model.dart';
import 'package:ecom/utils/popups/loaders.dart';
import 'package:get/get.dart';

class BrandController extends GetxController {
  static BrandController get instance => Get.find();

  RxBool isLoading = true.obs;
  final RxList<BrandModel> allBrands = <BrandModel>[].obs;
  final RxList<BrandModel> feacturedBrands = <BrandModel>[].obs;
  final brandRepositoty = Get.put(BrandRepository());

  @override
  void onInit() {
    getFeacturedBrands();
    super.onInit();
  }

  /// Load Brands
  Future<void> getFeacturedBrands() async {
    try {
      // shows loader white loading
      isLoading.value = true;

      final brands = await brandRepositoty.getAllBrands();

      allBrands.assignAll(brands);

      feacturedBrands.assignAll(
        allBrands.where((brand) => brand.isFeatured ?? false).take(4),
      );
    } catch (e) {
      AppLoaders.errorSnackBar(title: 'Oh Shit!', message: e.toString());
    } finally {
      // stop loader
      isLoading.value = false;
    }
  }

  /// Get Products for specific brand.
  Future<List<ProductModel>> getBrandProducts({
    required brandId,
    int limit = -1,
  }) async {
    try {
      final products = await ProductRepository.instance.getBrandProducts(
        brandId: brandId, limit: limit
      );

      return products;
    } catch (e) {
      AppLoaders.errorSnackBar(title: 'Oh shit!', message: e.toString());
      return [];
    }
  }

  /// Get Brands for category.
  Future<List<BrandModel>> getBrandsForCategory(String categoryId) async {
    try {
      final brands = await brandRepositoty.getBrandsForCategory(categoryId);

      return brands;
    } catch (e) {
      AppLoaders.errorSnackBar(title: 'Oh shit!', message: e.toString());
      return [];
    }
  }
}
