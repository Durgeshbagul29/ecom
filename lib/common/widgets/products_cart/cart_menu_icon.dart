import 'package:ecom/features/shop/controllers/product/cart_controller.dart';
import 'package:ecom/features/shop/screens/cart/cart_screen.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MyCartCounterIcon extends StatelessWidget {
  const MyCartCounterIcon({super.key, required this.iconColor});

  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    // Get an instance of the controller
    final cartController = Get.put(CartController());

    return Stack(
      children: [
        IconButton(
          onPressed: () => Get.to(() => CartScreen()),
          icon: Icon(Icons.shopping_cart, color: iconColor),
        ),
        Positioned(
          right: 1,
          top: 1,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.xs,
              vertical: AppSizes.xs / 2,
            ),
            decoration: BoxDecoration(
              color: AppColors.yellow.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(100),
            ),
            child: Center(
              child: Obx(
                () => Text(
                  cartController.numOfcartitems.value.toString(),
                  style: Theme.of(context).textTheme.labelLarge!.apply(
                    color: AppColors.black,
                    fontSizeFactor: 1,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
