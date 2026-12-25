import 'package:ecom/common/widgets/icons/app_circular_icon.dart';
import 'package:ecom/features/shop/controllers/product/cart_controller.dart';
import 'package:ecom/features/shop/models/product_model.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:ecom/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class BottomAddToCart extends StatelessWidget {
  const BottomAddToCart({super.key, required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final isDark = AppHelperFunctions.isDarkMode(context);
    final cartController = CartController.instance;
    cartController.updateAlreadyAddedProductCount(product);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.defaultSpace,
        vertical: AppSizes.defaultSpace / 2,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkerGrey : AppColors.light,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(AppSizes.cardRadiusLg),
          topRight: Radius.circular(AppSizes.cardRadiusLg),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Obx(() {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  /// Minus Button
                  AppCircularIcon(
                    icon: Iconsax.minus,
                    backgroundColor: cartController.productQuantityInCart.value > 0
                        ? AppColors.darkGrey
                        : AppColors.grey,
                    width: 40,
                    height: 40,
                    color: AppColors.white,
                    onPressed: cartController.decrementProductQuantity,
                  ),
                  const SizedBox(width: AppSizes.spaceBtwItems),

                  /// Quantity Counter
                  Text(
                    cartController.productQuantityInCart.value.toString(),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(width: AppSizes.spaceBtwItems),

                  /// Add Button
                  AppCircularIcon(
                    icon: Iconsax.add,
                    backgroundColor: AppColors.black,
                    width: 40,
                    height: 40,
                    color: AppColors.white,
                    onPressed: () =>
                        cartController.incrementProductQuantity(product),
                  ),
                ],
              ),
              ElevatedButton(
                onPressed: () => cartController.addToCart(product),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(AppSizes.md),
                  backgroundColor: AppColors.black,
                  side: const BorderSide(color: AppColors.black),
                ),
                child: const Text('Add to cart'),
              ),
            ],
          );
        }),
      ),
    );
  }
}
