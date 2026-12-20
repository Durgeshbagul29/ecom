import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecom/common/custom_shapes/curved_edges/curved_edges_widget.dart';
import 'package:ecom/common/widgets/appbar/appbar.dart';
import 'package:ecom/common/widgets/images_design/app_rounded_image.dart';
import 'package:ecom/common/widgets/products_cart/favourite_icon.dart';
import 'package:ecom/features/shop/controllers/product/images_controller.dart';
import 'package:ecom/features/shop/models/product_model.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/images.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:ecom/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProductImageSlider extends StatelessWidget {
  const ProductImageSlider({super.key, required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    /// Dark Mode
    final isDark = AppHelperFunctions.isDarkMode(context);

    final controller = Get.put(ImagesController());
    final images = controller.getAllProductImages(product);

    return AppCurvedEdgesWidget(
      child: Container(
        color: isDark ? AppColors.darkerGrey : AppColors.light,
        child: Stack(
          children: [
            // Main Large Image
            SizedBox(
              height: 400,
              child: Padding(
                padding: const EdgeInsets.only(
                  left: AppSizes.productImageRadius * 2,
                  right: AppSizes.productImageRadius * 2,
                  bottom: AppSizes.productImageRadius * 2,
                  top: AppSizes.appBarHeight,
                ),
                child: Center(
                  child: Obx(() {
                    final image = controller.selectedProductImage.value;
                    return GestureDetector(
                      onTap: () {
                        if (image.isNotEmpty) {
                          controller.showEnlargedImage(image);
                        }
                      },
                      child: image.isEmpty
                          ? Image.asset(
                              AppImages.noProductImage,
                              fit: BoxFit.contain,
                            )
                          : image.startsWith('http')
                          ? CachedNetworkImage(
                              imageUrl: image,
                              fit: BoxFit.contain,
                              progressIndicatorBuilder:
                                  (_, __, downloadProgress) =>
                                      CircularProgressIndicator(
                                        value: downloadProgress.progress,
                                        color: AppColors.primary,
                                      ),
                              errorWidget: (_, __, ___) =>
                                  const Icon(Icons.error),
                            )
                          : Image.asset(image, fit: BoxFit.contain),
                    );
                  }),
                ),
              ),
            ),

            // Image Slider
            if (images.isNotEmpty)
              Positioned(
                bottom: 30,
                right: 0,
                left: AppSizes.sm,
                child: SizedBox(
                  height: 80,
                  child: ListView.separated(
                    itemCount: images.length,
                    shrinkWrap: true,
                    scrollDirection: Axis.horizontal,
                    physics: const AlwaysScrollableScrollPhysics(),
                    separatorBuilder: (_, __) =>
                        const SizedBox(width: AppSizes.spaceBtwItems),
                    itemBuilder: (_, index) => Obx(() {
                      final imageSelected =
                          controller.selectedProductImage.value ==
                          images[index];

                      return AppRoundedImage(
                        imageUrl: images[index],
                        isNetworking: images[index].startsWith('http'),
                        backgroundColor: isDark
                            ? AppColors.dark
                            : AppColors.white,
                        width: 80,
                        fit: BoxFit.contain,
                        onPressed: () =>
                            controller.selectedProductImage.value =
                                images[index],
                        border: Border.all(
                          color: imageSelected
                              ? AppColors.primary
                              : Colors.transparent,
                        ),
                        padding: const EdgeInsets.all(AppSizes.sm),
                      );
                    }),
                  ),
                ),
              ),

            /// Appbar with Icons
            CustomAppBar(
              showBackArrow: true,
              actions: [
                FavouriteIcon(
                  productId: product.id,
                  product: product,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
