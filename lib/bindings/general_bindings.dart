import 'package:ecom/data/repositories/user/user_repository.dart';
import 'package:ecom/features/shop/controllers/order_controller.dart';
import 'package:ecom/features/shop/controllers/product/cart_controller.dart';
import 'package:ecom/features/shop/controllers/product/product_controller.dart';
import 'package:ecom/features/shop/controllers/product/variation_controller.dart';
import 'package:ecom/utils/helpers/network_manager.dart';
import 'package:get/get.dart';

/// Registers app-wide persistent services before any route or controller runs.
class GeneralBindings extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<NetworkManager>()) {
      Get.put<NetworkManager>(NetworkManager(), permanent: true);
    }
    if (!Get.isRegistered<UserRepository>()) {
      Get.put<UserRepository>(UserRepository(), permanent: true);
    }
    if (!Get.isRegistered<ProductController>()) {
      Get.put<ProductController>(ProductController(), permanent: true);
    }
    if (!Get.isRegistered<VariationController>()) {
      Get.put<VariationController>(VariationController(), permanent: true);
    }
    if (!Get.isRegistered<CartController>()) {
      Get.put<CartController>(CartController(), permanent: true);
    }
    if (!Get.isRegistered<OrderController>()) {
      Get.put<OrderController>(OrderController(), permanent: true);
    }
  }
}
