import 'package:ecom/features/shop/controllers/product/cart_controller.dart';
import 'package:ecom/features/shop/models/product_model.dart';
import 'package:ecom/features/shop/screens/product_details/product_details_screen.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/enums.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class ProductAddToCartButton extends StatelessWidget {
  const ProductAddToCartButton({super.key, required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final cartController = CartController.instance;

    const buttonBorderRadius = BorderRadius.only(
      topLeft: Radius.circular(AppSizes.cardRadiusMd),
      bottomRight: Radius.circular(AppSizes.productImageRadius),
    );

    return Obx(() {
      final productQuantityInCart = cartController.getProductQuantityInCart(
        product.id,
      );
      return Material(
        color: productQuantityInCart > 0 ? AppColors.primary : AppColors.dark,
        borderRadius: buttonBorderRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: buttonBorderRadius,
          onTap: () {
            // If the product is a single product, add it directly to the cart.
            // Otherwise, open product details for variation selection.
            final isSingleProduct =
                product.productType == ProductType.single.name ||
                product.productType == ProductType.single.toString();

            if (isSingleProduct) {
              final cartItem = cartController.convertToCartItem(product, 1);
              cartController.addOneToCart(cartItem);
            } else {
              Get.to(() => ProductDetailsScreen(product: product));
            }
          },
          child: SizedBox(
            width: AppSizes.iconLg * 1.2,
            height: AppSizes.iconLg * 1.2,
            child: Center(
              child: productQuantityInCart > 0
                  ? Text(
                      productQuantityInCart.toString(),
                      style: Theme.of(
                        context,
                      ).textTheme.bodyLarge!.apply(color: AppColors.white),
                    )
                  : const Icon(Iconsax.add, color: AppColors.white),
            ),
          ),
        ),
      );
    });
  }
}
