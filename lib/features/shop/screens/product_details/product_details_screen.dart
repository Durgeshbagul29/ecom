import 'package:ecom/common/widgets/system_ui/app_system_ui_overlay.dart';
import 'package:ecom/common/widgets/texts/app_section_heading.dart';
import 'package:ecom/features/shop/controllers/product/variation_controller.dart';
import 'package:ecom/features/shop/models/product_model.dart';
import 'package:ecom/features/shop/screens/checkout/checkout.dart';
import 'package:ecom/features/shop/screens/product_details/widgets/bottom_add_to_cart_widget.dart';
import 'package:ecom/features/shop/screens/product_details/widgets/product_attributes.dart';
import 'package:ecom/features/shop/screens/product_details/widgets/product_detail_image_slider.dart';
import 'package:ecom/features/shop/screens/product_details/widgets/product_meta_data.dart';
import 'package:ecom/features/shop/screens/product_details/widgets/product_rating_share.dart';
import 'package:ecom/features/shop/screens/product_reviews/product_reviews_screen.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/enums.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:ecom/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:readmore/readmore.dart';

class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({super.key, required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final isDark = AppHelperFunctions.isDarkMode(context);
    final variationController = Get.isRegistered<VariationController>()
        ? VariationController.instance
        : Get.put(VariationController());
    variationController.initProduct(product);

    return AppSystemUiOverlay(
      child: Scaffold(
        bottomNavigationBar: BottomAddToCart(product: product),
        body: Column(
          children: [
            /// Top Safe Area matching ProductImageSlider background (stays pinned on scroll)
            Container(
              width: double.infinity,
              color: isDark ? AppColors.darkerGrey : AppColors.light,
              child: const SafeArea(
                bottom: false,
                left: false,
                right: false,
                child: SizedBox.shrink(),
              ),
            ),

            /// Scrollable Product Details Content
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: SafeArea(
                  top: false,
                  bottom: false,
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        /// Product Image
                        ProductImageSlider(product: product),

                        /// Product Details
                        Padding(
                          padding: const EdgeInsets.only(
                            right: AppSizes.defaultSpace,
                            left: AppSizes.defaultSpace,
                            bottom: AppSizes.defaultSpace,
                          ),
                          child: Column(
                            children: [
                              /// Rating and Share
                              const ProductRatingShare(),

                              /// Product Meta Data Price and Title
                              ProductMetaData(product: product),

                              /// Attributes
                              if (product.productType ==
                                      ProductType.variable.name ||
                                  product.productType ==
                                      ProductType.variable.toString())
                                ProductAttributes(product: product),
                              const SizedBox(height: AppSizes.spaceBtwItems),

                              /// Checkout Button
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () =>
                                      Get.to(() => const CheckoutScreen()),
                                  child: const Text('Checkout'),
                                ),
                              ),
                              const SizedBox(height: AppSizes.spaceBtwSections),

                              /// Description
                              const AppSectionHeading(
                                title: 'Description',
                                showActionButton: false,
                              ),
                              const SizedBox(height: AppSizes.spaceBtwItems),
                              ReadMoreText(
                                (product.description != null &&
                                        product.description!.isNotEmpty)
                                    ? product.description!
                                    : 'No description available.',
                                trimLines: 2,
                                trimMode: TrimMode.Line,
                                trimCollapsedText: 'Show more',
                                trimExpandedText: 'Less',
                                moreStyle: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
                                lessStyle: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),

                              /// Reviews
                              const Divider(),
                              const SizedBox(height: AppSizes.spaceBtwItems),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const AppSectionHeading(
                                    title: 'Reviews (25)',
                                    showActionButton: false,
                                  ),
                                  IconButton(
                                    onPressed: () => Get.to(
                                      () => const ProductReviewsScreen(),
                                    ),
                                    icon: const Icon(
                                      Iconsax.arrow_right_3,
                                      size: 18,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSizes.spaceBtwSections),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
