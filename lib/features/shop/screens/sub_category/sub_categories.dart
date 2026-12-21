import 'package:ecom/common/widgets/appbar/appbar.dart';
import 'package:ecom/common/widgets/images_design/app_rounded_image.dart';
import 'package:ecom/common/widgets/products_cart/horizontal_product_card.dart';
import 'package:ecom/common/widgets/shimmers/horizontal_product_shimmer.dart';
import 'package:ecom/common/widgets/texts/app_section_heading.dart';
import 'package:ecom/features/shop/controllers/category_controller.dart';
import 'package:ecom/features/shop/models/category_model.dart';
import 'package:ecom/features/shop/screens/all_products/all_products.dart';
import 'package:ecom/utils/constants/images.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:ecom/utils/helpers/cloud_helpers.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SubCategoriesScreen extends StatelessWidget {
  const SubCategoriesScreen({super.key, required this.catrgory});

  final CategoryModel catrgory;

  @override
  Widget build(BuildContext context) {
    final controller = CategoryController.instance;

    return Scaffold(
      appBar: CustomAppBar(title: Text(catrgory.name), showBackArrow: true),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(AppSizes.defaultSpace),
            child: Column(
              children: [
                /// Banner
                AppRoundedImage(
                  imageUrl: AppImages.homeBanner4,
                  width: double.infinity,
                  applyImageRadius: true,
                ),
                const SizedBox(height: AppSizes.spaceBtwSections),

                /// Sub-Categories
                FutureBuilder(
                  future: controller.getSubCategories(catrgory.id),
                  builder: (context, asyncSnapshot) {
                    /// Handle Loader, No Record,OR Error Message
                    const loader = AppHorizontalProductShimmer();
                    final widget = AppCloudHelperFunction.checkMultiRecordState(
                      snapshot: asyncSnapshot,
                      loader: loader,
                    );
                    if (widget != null) return widget;

                    // Record Found
                    final subCategories = asyncSnapshot.data!;

                    return ListView.builder(
                      shrinkWrap: true,
                      itemCount: subCategories.length,
                      physics: const NeverScrollableScrollPhysics(),
                      itemBuilder: (_, index) {
                        final subcategory = subCategories[index];

                        return FutureBuilder(
                          future: controller.getCategoryProducts(
                            categoryId: subcategory.id,
                          ),
                          builder: (context, snapshot) {
                            /// Handle Loader, No Record,OR Error Message
                            const loader = AppHorizontalProductShimmer();
                            final widget =
                                AppCloudHelperFunction.checkMultiRecordState(
                                  snapshot: snapshot,
                                  loader: loader,
                                );
                            if (widget != null) return widget;

                            // Products Record Found
                            final products = snapshot.data!;

                            return Column(
                              children: [
                                /// Heading
                                AppSectionHeading(
                                  title: subcategory.name,
                                  onPressed: () => Get.to(
                                    () => AllProductsScreen(
                                      title: subcategory.name,
                                      futureMethod: controller
                                          .getCategoryProducts(
                                            categoryId: subcategory.id,
                                            limit: -1,
                                          ),
                                    ),
                                  ),
                                ),
                                const SizedBox(
                                  height: AppSizes.spaceBtwItems / 2,
                                ),

                                /// Horizontal Product Cards
                                SizedBox(
                                  height: 120,
                                  child: ListView.separated(
                                    itemCount: products.length,
                                    scrollDirection: Axis.horizontal,
                                    separatorBuilder: (_, __) => const SizedBox(
                                      width: AppSizes.spaceBtwItems,
                                    ),
                                    itemBuilder: (context, index) =>
                                         HorizontalProductCard(product: products[index]),
                                  ),
                                ),
                              ],
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
