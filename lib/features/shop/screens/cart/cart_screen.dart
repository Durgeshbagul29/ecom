import 'package:ecom/common/widgets/appbar/appbar.dart';
import 'package:ecom/common/widgets/loaders/animation_loader.dart';
import 'package:ecom/features/shop/controllers/product/cart_controller.dart';
import 'package:ecom/features/shop/screens/cart/widgets/cart_product_items.dart';
import 'package:ecom/features/shop/screens/checkout/checkout.dart';
import 'package:ecom/navigation_menu.dart';
import 'package:ecom/utils/constants/images.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cartController = CartController.instance;

    return Scaffold(
      appBar: CustomAppBar(
        title: Text('Cart', style: Theme.of(context).textTheme.headlineSmall),
        showBackArrow: true,
      ),
      body: Obx(() {
        // Nothing Found Widget
        final emptyWidget = AnimationLoaderWidget(
          text: 'Oops! Cart is Empty',
          animation: AppImages.cartAnimation,
          showAction: true,
          actionText: 'Let\'s fill it ',
          onActionPressed: () => Get.off(() => const NavigationMenu()),
        );

        if (cartController.cartItems.isEmpty) {
          return emptyWidget;
        } else {
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.defaultSpace),

              /// Items in cart
              child: CartProductItems(),
            ),
          );
        }
      }),

      bottomNavigationBar: cartController.cartItems.isEmpty
          ? const SizedBox()
          : SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.defaultSpace,
                  vertical: AppSizes.xs,
                ),
                child: ElevatedButton(
                  onPressed: () => Get.to(() => const CheckoutScreen()),
                  child: Obx(
                    () => Text(
                      'Checkout ₹ ${cartController.totalcartPrice.value}',
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
