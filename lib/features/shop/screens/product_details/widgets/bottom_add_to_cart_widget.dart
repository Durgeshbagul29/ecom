import 'package:ecom/common/widgets/icons/app_circular_icon.dart';
import 'package:ecom/features/shop/controllers/product/product_controller.dart';
import 'package:ecom/features/shop/controllers/product/variation_controller.dart';
import 'package:ecom/features/shop/models/product_model.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:ecom/utils/helpers/helper_functions.dart';
import 'package:ecom/utils/popups/loaders.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class BottomAddToCart extends StatelessWidget {
  const BottomAddToCart({super.key, required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final isDark = AppHelperFunctions.isDarkMode(context);
    final variationController = Get.isRegistered<VariationController>()
        ? VariationController.instance
        : Get.put(VariationController());
    final productController = Get.isRegistered<ProductController>()
        ? ProductController.instance
        : Get.put(ProductController());

    final isVariable = !productController.isSingleProduct(product);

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
          final selectedVariation = variationController.selectedVariation.value;
          final hasSelectedVariation = selectedVariation.id.isNotEmpty;
          final availableStock = isVariable && hasSelectedVariation
              ? selectedVariation.stock
              : product.stock;
          final quantity = variationController.quantity.value;

          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  AppCircularIcon(
                    icon: Iconsax.minus,
                    backgroundColor: quantity > 1
                        ? AppColors.darkGrey
                        : AppColors.grey,
                    width: 40,
                    height: 40,
                    color: AppColors.white,
                    onPressed: quantity > 1
                        ? variationController.decrementQuantity
                        : null,
                  ),
                  const SizedBox(width: AppSizes.spaceBtwItems),
                  Text(
                    '$quantity',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(width: AppSizes.spaceBtwItems),
                  AppCircularIcon(
                    icon: Iconsax.add,
                    backgroundColor: availableStock > quantity
                        ? AppColors.black
                        : AppColors.grey,
                    width: 40,
                    height: 40,
                    color: AppColors.white,
                    onPressed: availableStock > quantity
                        ? () => variationController.incrementQuantity(
                              availableStock,
                            )
                        : null,
                  ),
                ],
              ),
              ElevatedButton(
                onPressed: () {
                  if (isVariable && !hasSelectedVariation) {
                    AppLoaders.warningSnackBar(
                      title: 'Select Variation',
                      message:
                          'Please select product options before adding to cart.',
                    );
                    return;
                  }
                  if (availableStock <= 0) {
                    AppLoaders.warningSnackBar(
                      title: 'Out of Stock',
                      message: 'This product is currently out of stock.',
                    );
                    return;
                  }
                  AppLoaders.successSnackBar(
                    title: 'Added to Cart',
                    message: '$quantity × ${product.title} added to your cart.',
                  );
                },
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
