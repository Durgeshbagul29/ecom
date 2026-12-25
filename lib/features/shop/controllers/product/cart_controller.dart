import 'package:ecom/features/shop/controllers/product/variation_controller.dart';
import 'package:ecom/features/shop/models/cart_item_model.dart';
import 'package:ecom/features/shop/models/product_model.dart';
import 'package:ecom/features/shop/screens/cart/widgets/remove_cart_item_dialog.dart';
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

  /// Add items in the cart
  void addToCart(ProductModel product) {
    // Quantity Check
    if (productQuantityInCart.value < 1) {
      AppLoaders.customSnackBar(message: 'Select Quantity');
      return;
    }

    final isVariableProduct =
        product.productType == ProductType.variable.name ||
        product.productType == ProductType.variable.toString();

    // Variation Selected ?
    if (isVariableProduct &&
        variationController.selectedVariation.value.id.isEmpty) {
      AppLoaders.customSnackBar(message: 'Select Variation');
      return;
    }

    // Out of stock status
    if (isVariableProduct) {
      if (variationController.selectedVariation.value.stock < 1) {
        AppLoaders.warningSnackBar(
          message: 'Selected variation is out of stock.',
          title: 'Oh Snap!',
        );
        return;
      }
    } else {
      if (product.stock < 1) {
        AppLoaders.warningSnackBar(
          title: 'Oh Snap!',
          message: 'Selected Product is out of stock.',
        );
        return;
      }
    }

    // Convert the ProductModel to a CartItemModel with the given quantity
    final selectedcartItem = convertToCartItem(
      product,
      productQuantityInCart.value,
    );

    // Check if item already exist
    final existingCartItemIndex = cartItems.indexWhere(
      (cartItem) =>
          cartItem.productId == selectedcartItem.productId &&
          cartItem.variationId == selectedcartItem.variationId,
    );

    if (existingCartItemIndex >= 0) {
      // This quantity is alredy added or Updated/Removed from the design (Cart(-))
      cartItems[existingCartItemIndex].quantity = selectedcartItem.quantity;
    } else {
      // Add new item to the cart
      cartItems.add(selectedcartItem);
    }

    // Update the cart
    updateCart();

    AppLoaders.customSnackBar(message: 'Product added to cart successfully');
  }  

  /// This function converts a ProductModel to a CartItemModel
  CartItemModel convertToCartItem(ProductModel product, int quantity) {
    if (product.productType == ProductType.single.name ||
        product.productType == ProductType.single.toString()) {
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

  /// Add one item to cart
  void addOneToCart(CartItemModel item) {
    int index = cartItems.indexWhere(
      (cartItem) =>
          cartItem.productId == item.productId &&
          cartItem.variationId == item.variationId,
    );

    if (index >= 0) {
      cartItems[index].quantity += 1;
    } else {
      cartItems.add(item);
    }

    updateCart();
  }

  /// Remove one item from cart
  void removeOneFromCart(CartItemModel item) {
    int index = cartItems.indexWhere(
      (cartItem) =>
          cartItem.productId == item.productId &&
          cartItem.variationId == item.variationId,
    );

    if (index >= 0) {
      if (cartItems[index].quantity > 1) {
        cartItems[index].quantity -= 1;
      } else {
        // Show dialog before completely removing
        cartItems[index].quantity == 1
            ? removeFromCartDialog(index)
            : cartItems.removeAt(index);
      }
      updateCart();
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
          AppLoaders.customSnackBar(message: 'Product removed from the Cart.');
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

  // Clear items from card
  void clearCart() {
    productQuantityInCart.value = 0;
    cartItems.clear();
    updateCart();
  }
}
