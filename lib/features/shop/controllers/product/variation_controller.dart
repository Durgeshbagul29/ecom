import 'package:ecom/features/shop/controllers/product/images_controller.dart';
import 'package:ecom/features/shop/controllers/product/product_controller.dart';
import 'package:ecom/features/shop/models/product_model.dart';
import 'package:ecom/features/shop/models/product_variation_model.dart';
import 'package:ecom/utils/constants/enums.dart';
import 'package:get/get.dart';

class VariationController extends GetxController {
  static VariationController get instance => Get.find();

  /// Variables
  final RxMap<String, String> selectedAttributes = <String, String>{}.obs;
  final RxString variationStockStatus = ''.obs;
  final Rx<ProductVariationModel> selectedVariation =
      ProductVariationModel.empty().obs;
  final RxInt quantity = 1.obs;

  String _currentProductId = '';

  /// Initialize / reset controller state when opening a different product.
  void initProduct(ProductModel product) {
    if (_currentProductId == product.id) return;
    _currentProductId = product.id;
    resetSelectedAttributes();
    quantity.value = 1;

    _selectDefaultVariation(product);
  }

  /// Auto-select a default variation for variable products only (preferring in-stock).
  void _selectDefaultVariation(ProductModel product) {
    final isVariable =
        product.productType == ProductType.variable.name ||
        product.productType == ProductType.variable.toString();
    if (!isVariable) return;

    final validVariations = (product.productVariations ?? [])
        .where((variation) => variation.id.isNotEmpty)
        .toList();
    if (validVariations.isEmpty) return;

    final defaultVariation = validVariations.firstWhere(
      (variation) => variation.stock > 0,
      orElse: () => validVariations.first,
    );

    selectedAttributes.assignAll(defaultVariation.attributeValues);
    selectedVariation.value = defaultVariation;
    getProductVariationStockStatus();

    if (defaultVariation.image.isNotEmpty &&
        Get.isRegistered<ImagesController>()) {
      ImagesController.instance.selectedProductImage.value =
          defaultVariation.image;
    }
  }

  /// Select Attribute and Variation
  void onAttributeSelected(
    ProductModel product,
    String attributeName,
    String attributeValue,
  ) {
    final selected = Map<String, String>.from(selectedAttributes);
    selected[attributeName] = attributeValue;
    selectedAttributes.assignAll(selected);

    final variations = product.productVariations ?? [];
    final matchedVariation = variations.firstWhere(
      (variation) =>
          _isSameAttributeValues(variation.attributeValues, selected),
      orElse: () => ProductVariationModel.empty(),
    );

    // Update main product image if variation has its own image
    if (matchedVariation.image.isNotEmpty &&
        Get.isRegistered<ImagesController>()) {
      ImagesController.instance.selectedProductImage.value =
          matchedVariation.image;
    }

    selectedVariation.value = matchedVariation;
    getProductVariationStockStatus();

    // Clamp quantity to the selected variation's stock
    if (matchedVariation.id.isNotEmpty) {
      if (matchedVariation.stock <= 0) {
        quantity.value = 1;
      } else if (quantity.value > matchedVariation.stock) {
        quantity.value = matchedVariation.stock;
      }
    }
  }

  /// Check if selected attributes match any variation attributes
  bool _isSameAttributeValues(
    Map<String, String> variationAttributes,
    Map<String, String> selectedAttributes,
  ) {
    if (variationAttributes.length != selectedAttributes.length) return false;

    for (final key in variationAttributes.keys) {
      if (variationAttributes[key] != selectedAttributes[key]) return false;
    }

    return true;
  }

  /// Check attribute availability / stock in variations
  Set<String> getAttributesAvailabilityInVariation(
    List<ProductVariationModel> variations,
    String attributeName,
  ) {
    return variations
        .where(
          (variation) =>
              variation.attributeValues[attributeName] != null &&
              variation.attributeValues[attributeName]!.isNotEmpty &&
              variation.stock > 0,
        )
        .map((variation) => variation.attributeValues[attributeName]!)
        .toSet();
  }

  /// Get formatted price for the currently selected variation
  String getVariationPrice() {
    final productController = Get.isRegistered<ProductController>()
        ? ProductController.instance
        : Get.put(ProductController());
    final price = selectedVariation.value.salePrice > 0
        ? selectedVariation.value.salePrice
        : selectedVariation.value.price;
    return productController.formatPrice(price);
  }

  /// Check Product Variation Stock Status
  void getProductVariationStockStatus() {
    variationStockStatus.value = selectedVariation.value.stock > 0
        ? 'In Stock'
        : 'Out of Stock';
  }

  /// Increment quantity up to available stock
  void incrementQuantity(int maxStock) {
    if (maxStock > 0 && quantity.value < maxStock) {
      quantity.value++;
    }
  }

  /// Decrement quantity down to 1
  void decrementQuantity() {
    if (quantity.value > 1) {
      quantity.value--;
    }
  }

  /// Reset Selected Attributes when switching products
  void resetSelectedAttributes() {
    selectedAttributes.clear();
    variationStockStatus.value = '';
    selectedVariation.value = ProductVariationModel.empty();
  }
}
