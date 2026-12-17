import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecom/data/repositories/product/product_repository.dart';
import 'package:ecom/features/shop/models/product_model.dart';
import 'package:ecom/utils/popups/loaders.dart';
import 'package:get/get.dart';

class AllProductController extends GetxController {
  static AllProductController get instance => Get.find();

  final productRepository = ProductRepository.instance;
  final RxString salectedSortOption = 'Name'.obs;
  final RxList<ProductModel> products = <ProductModel>[].obs;

  Future<List<ProductModel>> fetchProductsByQuery(Query? query) async {
    try {
      if (query == null) return [];

      final products = await productRepository.fetchProductsByQuery(query);

      return products;
    } catch (e) {
      AppLoaders.errorSnackBar(title: 'Oh Shit!', message: e.toString());
      return [];
    }
  }

  void sortProducts(String sortOption) {
    salectedSortOption.value = sortOption;

    switch (sortOption) {
      case 'Name':
        products.sort((a, b) => a.title.compareTo(b.title));
        break;
      case 'Higher Price':
        products.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'Lower Price':
        products.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'Newest':
        products.sort((a, b) => a.date!.compareTo(b.date!));
        break;
      case 'Sale':
        products.sort((a, b) {
          if (b.salePrice > 0) {
            return b.salePrice.compareTo(a.salePrice);
          } else if (a.salePrice > 0) {
            return -1;
          } else {
            return 1;
          }
        });
        break;
      default:
        // Default sorting option: Name
        products.sort((a, b) => a.title.compareTo(b.title));
    }
  }

  void assignProducts(List<ProductModel> products) {
    // Asign products to the 'products' list
    this.products.assignAll(products);
    sortProducts('Name');
  }
}
