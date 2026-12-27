import 'package:ecom/common/widgets/screens/success_screen.dart';
import 'package:ecom/data/repositories/authentication/authentication_repository.dart';
import 'package:ecom/data/repositories/order/order_repository.dart';
import 'package:ecom/features/personalization/controllers/address_controller.dart';
import 'package:ecom/features/shop/controllers/checkout_controller.dart';
import 'package:ecom/features/shop/controllers/product/cart_controller.dart';
import 'package:ecom/features/shop/models/order_model.dart';
import 'package:ecom/features/shop/screens/order/order_screen.dart';
import 'package:ecom/routes/app_routes.dart';
import 'package:ecom/utils/constants/enums.dart';
import 'package:ecom/utils/constants/images.dart';
import 'package:ecom/utils/helpers/network_manager.dart';
import 'package:ecom/utils/popups/full_screen_loader.dart';
import 'package:ecom/utils/popups/loaders.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OrderController extends GetxController {
  static OrderController get instance => Get.find();

  /// Variables
  final cartController = CartController.instance;
  AddressController get addressController =>
      Get.isRegistered<AddressController>()
          ? Get.find<AddressController>()
          : Get.put(AddressController());
  CheckoutController get checkoutController =>
      Get.isRegistered<CheckoutController>()
          ? Get.find<CheckoutController>()
          : Get.put(CheckoutController());
  final orderRepository = Get.isRegistered<OrderRepository>()
      ? Get.find<OrderRepository>()
      : Get.put(OrderRepository(), permanent: true);
  final RxBool isProcessing = false.obs;

  /// Fetch user's order history
  Future<List<OrderModel>> fetchUserOrders() async {
    try {
      final userOrders = await orderRepository.fetchUserOrders();
      return userOrders;
    } catch (e) {
      AppLoaders.warningSnackBar(title: 'Oh Snap!', message: e.toString());
      return [];
    }
  }

  /// Process and save a new order for the authenticated user.
  Future<void> processOrder(double totalAmount) async {
    if (isProcessing.value) return;

    var loaderOpen = false;
    isProcessing.value = true;
    try {
      // Get user authentication Id
      final userId = AuthenticationRepository.instance.authUser?.uid ?? '';
      if (userId.isEmpty) {
        AppLoaders.errorSnackBar(
          title: 'Oh Snap!',
          message: 'Unable to find user information. Try again in few minutes.',
        );
        return;
      }

      // Ensure cart has items
      if (cartController.cartItems.isEmpty) {
        AppLoaders.warningSnackBar(
          title: 'Empty Cart',
          message: 'Add item in the cart for order to proceed.',
        );
        return;
      }

      // Ensure payment method is selected
      final paymentMethod = checkoutController.selectedPaymentMethod.value.name;
      if (paymentMethod.isEmpty) {
        AppLoaders.warningSnackBar(
          title: 'Select Payment Method',
          message: 'Please select a payment method to proceed.',
        );
        return;
      }

      // Ensure delivery address is selected
      if (addressController.selectedAddress.value.id.isEmpty) {
        AppLoaders.warningSnackBar(
          title: 'Select Address',
          message: 'Please select a delivery address to proceed.',
        );
        return;
      }

      // Start loader
      FullScreenLoader.openLoadingDialog(
        'Processing your order...',
        AppImages.bubbleLoading,
      );
      loaderOpen = true;

      // Check internet connectivity
      final isConnected = await NetworkManager.instance.isConnected();
      if (!isConnected) {
        FullScreenLoader.stopLoading();
        loaderOpen = false;
        AppLoaders.warningSnackBar(
          title: 'No Internet Connection',
          message: 'Please check your connection and try again.',
        );
        return;
      }

      // Add details
      final order = OrderModel(
        id: UniqueKey().toString(),
        userId: userId,
        status: OrderStatus.processing,
        totalAmount: totalAmount,
        orderDate: DateTime.now(),
        paymentMethod: paymentMethod,
        address: addressController.selectedAddress.value,
        deliveryDate: DateTime.now().add(const Duration(days: 3)),
        items: cartController.cartItems.toList(),
      );

      // Save the order to Firestore
      await orderRepository.saveOrder(order, userId);

      // Update the cart status
      cartController.clearCart();

      // Remove loader before navigating
      FullScreenLoader.stopLoading();
      loaderOpen = false;

      // Show success screen
      Get.off(
        () => SuccessScreen(
          image: AppImages.orderConfirmedAnimation,
          title: 'Payment Success!',
          subTitle: 'Your item will be shipped soon!',
          onTap: () => Get.offUntil(
            GetPageRoute<dynamic>(page: () => const OrderScreen()),
            (route) =>
                route.settings.name == AppRoutes.navigationMenu ||
                route.isFirst,
          ),
        ),
      );
    } catch (e) {
      if (loaderOpen) {
        FullScreenLoader.stopLoading();
        loaderOpen = false;
      }
      AppLoaders.errorSnackBar(title: 'Oh Snap!', message: e.toString());
    } finally {
      if (loaderOpen) {
        FullScreenLoader.stopLoading();
      }
      isProcessing.value = false;
    }
  }
}
