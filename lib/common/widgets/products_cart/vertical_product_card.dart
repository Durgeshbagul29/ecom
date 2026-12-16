import 'package:ecom/common/custom_shapes/containers/circular_container.dart';
import 'package:ecom/common/styles/shadows.dart';
import 'package:ecom/common/widgets/icons/app_circular_icon.dart';
import 'package:ecom/common/widgets/images_design/app_rounded_image.dart';
import 'package:ecom/common/widgets/texts/brand_title_text_with_verified_icon.dart';
import 'package:ecom/common/widgets/texts/product_price_text.dart';
import 'package:ecom/common/widgets/texts/product_title_text.dart';
import 'package:ecom/features/shop/models/product_model.dart';
import 'package:ecom/features/shop/screens/product_details/product_details_screen.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/images.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:ecom/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class VerticalProductCard extends StatelessWidget {
  const VerticalProductCard({super.key, this.product});

  final ProductModel? product;

  String? _calculateSalePercentage() {
    final p = product;
    if (p == null) return '25';
    if (p.salePrice <= 0 || p.price <= 0 || p.salePrice >= p.price) return null;
    final percentage = ((p.price - p.salePrice) / p.price) * 100;
    return percentage.round().toString();
  }

  String _formatPrice() {
    final p = product;
    if (p == null) return '100';
    final effectivePrice = p.salePrice > 0 ? p.salePrice : p.price;
    return effectivePrice % 1 == 0
        ? effectivePrice.toStringAsFixed(0)
        : effectivePrice.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    // Dark Mode Variable
    final isDark = AppHelperFunctions.isDarkMode(context);
    final salePercentage = _calculateSalePercentage();
    final imageUrl =
        (product != null && product!.thumbnail.isNotEmpty)
            ? product!.thumbnail
            : AppImages.belt;
    final isNetworkImage = imageUrl.startsWith('http');

    /// Product Container with side padding, color, edges, radius and shadow
    return GestureDetector(
      onTap: () => Get.to(() => const ProductDetailsScreen()),
      child: Container(
        width: 180,
        padding: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSizes.productImageRadius),
          color: isDark ? AppColors.darkerGrey : AppColors.white,
          boxShadow: [AppShadowStyle.verticalProductShadow],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Product Image, Wishlist Button and Discount Tag
            CircularContainer(
              height: 180,
              width: double.infinity,
              padding: const EdgeInsets.all(AppSizes.sm),
              backgroundColor: isDark ? AppColors.dark : AppColors.light,
              child: Stack(
                children: [
                  /// Product Image
                  Center(
                    child: AppRoundedImage(
                      imageUrl: imageUrl,
                      isNetworking: isNetworkImage,
                      applyImageRadius: true,
                      fit: BoxFit.contain,
                    ),
                  ),

                  /// Sale Tag
                  if (salePercentage != null)
                    Positioned(
                      top: 12,
                      child: CircularContainer(
                        radius: AppSizes.sm,
                        backgroundColor: AppColors.yellow.withValues(alpha: 0.8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.sm,
                          vertical: AppSizes.xs,
                        ),
                        child: Text(
                          '$salePercentage%',
                          style: Theme.of(context)
                              .textTheme
                              .labelLarge!
                              .apply(color: AppColors.secondary),
                        ),
                      ),
                    ),

                  /// Favourite Icon Button
                  const Positioned(
                    top: 0,
                    right: 0,
                    child: AppCircularIcon(
                      icon: Iconsax.heart5,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSizes.spaceBtwItems / 2),

            /// Product Details
            Padding(
              padding: const EdgeInsets.only(left: AppSizes.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ProductTitleText(
                    title: product?.title ?? "Men's Brown Belt",
                    smallSize: true,
                    textAlign: TextAlign.left,
                  ),
                  const SizedBox(height: AppSizes.spaceBtwItems / 2),

                  // Brand Text With Verified Icon
                  BrandTitleTextWithVerifiedIcon(
                    title: product?.brand?.name ?? 'Nike',
                  ),
                ],
              ),
            ),
            // Maintain spacing between each field equally for all cards
            const Spacer(),

            /// Price and Add Button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Product Price
                Padding(
                  padding: const EdgeInsets.only(left: AppSizes.sm),
                  child: ProductPriceText(price: _formatPrice()),
                ),

                Container(
                  decoration: const BoxDecoration(
                      color: AppColors.dark,
                      borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(AppSizes.cardRadiusMd),
                          bottomRight: Radius.circular(AppSizes.productImageRadius)
                      )
                  ),
                  child: const SizedBox(width: AppSizes.iconLg * 1.2, height: AppSizes.iconLg * 1.2,
                      child: Center(child: Icon(Iconsax.add, color: AppColors.white))),
                )
              ],
            )
          ],
        ),
      ),
    );
  }
}
