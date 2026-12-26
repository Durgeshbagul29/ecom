import 'package:ecom/features/shop/controllers/product/variation_controller.dart';
import 'package:ecom/features/shop/models/cart_item_model.dart';
import 'package:ecom/features/shop/models/product_model.dart';
import 'package:ecom/features/shop/screens/cart/widgets/remove_cart_item_dialog.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/enums.dart';
import 'package:ecom/utils/local_storage/storage_utility.dart';
import 'package:ecom/utils/popups/loaders.dart';
import 'package:get/get.dart';

class CartController extends GetxController {
  static CartController get instance => Get.find();

  // varibles
  RxInt numOfcartitems = 0.obs;
  RxDouble totalcartPrice = 0.0.obs;
  RxInt productQuantityInCart = 0.obs;
  RxList<CartItemModel> cartItems = <CartItemModel>[].obs;
  final variationController = VariationController.instance;

  CartController() {
    loadCartItems();
  }

  bool _isVariableProduct(ProductModel product) {
    return product.productType == ProductType.variable.name ||
        product.productType == ProductType.variable.toString();
  }

  bool _isSingleProduct(ProductModel product) {
    return product.productType == ProductType.single.name ||
        product.productType == ProductType.single.toString();
  }

  int _findCartItemIndex(String productId, String variationId) {
    return cartItems.indexWhere(
      (cartItem) =>
          cartItem.productId == productId &&
          cartItem.variationId == variationId,
    );
  }

  bool _validateStockAndVariation(
    ProductModel product, {
    required int quantity,
    required bool requireLessThanStock,
    String variationMessage = 'Please select a product variation first.',
  }) {
    final isVariable = _isVariableProduct(product);

    if (isVariable && variationController.selectedVariation.value.id.isEmpty) {
      AppLoaders.warningSnackBar(
        title: 'Select Variation',
        message: variationMessage,
      );
      return false;
    }

    final availableStock = isVariable
        ? variationController.selectedVariation.value.stock
        : product.stock;

    if (availableStock < 1) {
      AppLoaders.warningSnackBar(
        title: 'Oh Snap!',
        message: isVariable
            ? 'Selected variation is out of stock.'
            : 'Selected product is out of stock.',
      );
      return false;
    }

    final limitReached = requireLessThanStock
        ? quantity >= availableStock
        : quantity > availableStock;

    if (limitReached) {
      AppLoaders.warningSnackBar(
        title: 'Stock Limit Reached',
        message: 'Only $availableStock item(s) available in stock.',
      );
      return false;
    }

    return true;
  }

  void _showAddedToCartSnackBar({
    required bool isUpdate,
    required int quantity,
  }) {
    AppLoaders.customSnackBar(
      message: isUpdate
          ? 'Cart quantity updated to $quantity.'
          : 'Product has been added to the Cart.',
      backgroundColor: AppColors.success,
    );
  }

  /// Increment quantity for the current product in product details
  void incrementProductQuantity(ProductModel product) {
    if (!_validateStockAndVariation(
      product,
      quantity: productQuantityInCart.value,
      requireLessThanStock: true,
    )) {
      return;
    }

    productQuantityInCart.value += 1;
  }

  /// Decrement quantity for the current product in product details
  void decrementProductQuantity() {
    if (productQuantityInCart.value > 0) {
      productQuantityInCart.value -= 1;
    }
  }

  /// Add items in the cart
  void addToCart(ProductModel product) {
    // Quantity Check
    if (productQuantityInCart.value < 1) {
      AppLoaders.warningSnackBar(
        title: 'Select Quantity',
        message: 'Please select at least 1 item to add to cart.',
      );
      return;
    }

    // Variation & stock checks
    if (!_validateStockAndVariation(
      product,
      quantity: productQuantityInCart.value,
      requireLessThanStock: false,
      variationMessage:
          'Please select a product variation before adding to cart.',
    )) {
      return;
    }

    // Convert the ProductModel to a CartItemModel with the given quantity
    final selectedcartItem = convertToCartItem(
      product,
      productQuantityInCart.value,
    );

    // Check if item already exist
    final existingCartItemIndex = _findCartItemIndex(
      selectedcartItem.productId,
      selectedcartItem.variationId,
    );

    final isUpdate = existingCartItemIndex >= 0;
    if (isUpdate) {
      // This quantity is already added or updated/removed from the design (Cart(-))
      cartItems[existingCartItemIndex].quantity = selectedcartItem.quantity;
    } else {
      // Add new item to the cart
      cartItems.add(selectedcartItem);
    }

    // Update the cart
    updateCart();

    _showAddedToCartSnackBar(
      isUpdate: isUpdate,
      quantity: selectedcartItem.quantity,
    );
  }

  /// This function converts a ProductModel to a CartItemModel
  CartItemModel convertToCartItem(ProductModel product, int quantity) {
    if (_isSingleProduct(product)) {
      // Reset Variation in case of single product type.
      variationController.resetSelectedAttributes();
    }

    final variation = variationController.selectedVariation.value;
    final isVariation = variation.id.isNotEmpty;
    final price = isVariation
        ? variation.salePrice > 0.0
              ? variation.salePrice
              : variation.price
        : product.salePrice > 0.0
        ? product.salePrice
        : product.price;

    return CartItemModel(
      productId: product.id,
      title: product.title,
      price: price,
      quantity: quantity,
      variationId: variation.id,
      image: isVariation ? variation.image : product.thumbnail,
      brandName: product.brand != null ? product.brand!.name : '',
      selectedVariation: isVariation ? variation.attributeValues : null,
    );
  }

  /// Add a single (non-variable) product directly from a product card
  void addSingleProductToCart(ProductModel product) {
    final currentQty = getProductQuantityInCart(product.id);
    if (!_validateStockAndVariation(
      product,
      quantity: currentQty,
      requireLessThanStock: true,
    )) {
      return;
    }

    final cartItem = convertToCartItem(product, 1);
    addOneToCart(cartItem);

    _showAddedToCartSnackBar(
      isUpdate: currentQty > 0,
      quantity: currentQty + 1,
    );
  }

  /// Add one item to cart
  void addOneToCart(CartItemModel item) {
    final index = _findCartItemIndex(item.productId, item.variationId);

    if (index >= 0) {
      cartItems[index].quantity += 1;
    } else {
      cartItems.add(item);
    }

    updateCart();
  }

  /// Remove one item from cart
  void removeOneFromCart(CartItemModel item) {
    final index = _findCartItemIndex(item.productId, item.variationId);

    if (index >= 0) {
      if (cartItems[index].quantity > 1) {
        cartItems[index].quantity -= 1;
        updateCart();
      } else {
        // Show dialog before completely removing
        if (cartItems[index].quantity == 1) {
          removeFromCartDialog(index);
        } else {
          cartItems.removeAt(index);
          updateCart();
        }
      }
    }
  }

  /// Show confirmation dialog before removing item from cart
  void removeFromCartDialog(int index) {
    if (index < 0 || index >= cartItems.length) return;
    final item = cartItems[index];

    RemoveCartItemDialog.show(
      item: item,
      onConfirm: () {
        if (index >= 0 && index < cartItems.length) {
          cartItems.removeAt(index);
          updateCart();
          AppLoaders.customSnackBar(
            message: 'Product has been removed from the Cart.',
            backgroundColor: AppColors.error,
          );
        }
      },
    );
  }

  /// Update Cart Values
  void updateCart() {
    updateCartTotal();
    saveCartItems();
    cartItems.refresh();
  }

  void updateCartTotal() {
    double calculatedTotalPrice = 0.0;
    int calculatedNoOfItems = 0;

    for (var item in cartItems) {
      calculatedTotalPrice += (item.price) * item.quantity.toDouble();
      calculatedNoOfItems += item.quantity;
    }

    totalcartPrice.value = calculatedTotalPrice;
    numOfcartitems.value = calculatedNoOfItems;
  }

  void saveCartItems() {
    final cartItemStrings = cartItems.map((item) => item.toJson()).toList();
    AppLocalStorage().saveData('cartItems', cartItemStrings);
  }

  void loadCartItems() {
    final cartItemStrings = AppLocalStorage().readData<List<dynamic>>(
      'cartItems',
    );
    if (cartItemStrings != null) {
      cartItems.assignAll(
        cartItemStrings.map(
          (item) => CartItemModel.fromJson(item as Map<String, dynamic>),
        ),
      );
      updateCartTotal();
    }
  }

  /// Get Total Number of Items in the Cart
  int getProductQuantityInCart(String productId) {
    final foundItem = cartItems
        .where((item) => item.productId == productId)
        .fold(0, (previousValue, element) => previousValue + element.quantity);
    return foundItem;
  }

  // Get the total Quantity of the
  int getVariationQuantityInCart(String productId, String variationId) {
    final foundItem = cartItems.firstWhere(
      (item) => item.productId == productId && item.variationId == variationId,
      orElse: () => CartItemModel.empty(),
    );
    return foundItem.quantity;
  }

  /// -- Initialize already added Item's Count in the cart.
  void updateAlreadyAddedProductCount(ProductModel product) {
    // If product has no variations then calculate cartEntries and display total number.
    // Else make default entries to 0 and show cartEntries when variation is selected.
    if (_isSingleProduct(product)) {
      productQuantityInCart.value = getProductQuantityInCart(product.id);
    } else {
      // Get selected Variation if any...
      final variationId = variationController.selectedVariation.value.id;
      if (variationId.isNotEmpty) {
        productQuantityInCart.value = getVariationQuantityInCart(
          product.id,
          variationId,
        );
      } else {
        productQuantityInCart.value = 0;
      }
    }
  }

  // Clear items from card
  void clearCart() {
    productQuantityInCart.value = 0;
    cartItems.clear();
    updateCart();
  }
}
