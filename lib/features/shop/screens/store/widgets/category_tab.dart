import 'package:ecom/common/widgets/layouts/grid_layout.dart';
import 'package:ecom/common/widgets/products_cart/vertical_product_card.dart';
import 'package:ecom/common/widgets/shimmers/vertical_product_shimmer.dart';
import 'package:ecom/common/widgets/texts/app_section_heading.dart';
import 'package:ecom/features/shop/controllers/category_controller.dart';
import 'package:ecom/features/shop/models/category_model.dart';
import 'package:ecom/features/shop/screens/all_products/all_products.dart';
import 'package:ecom/features/shop/screens/store/widgets/category_brands.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:ecom/utils/helpers/cloud_helpers.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CategoryTab extends StatelessWidget {
  const CategoryTab({super.key, required this.category});

  final CategoryModel category;

  @override
  Widget build(BuildContext context) {
    final catController = CategoryController.instance;

    return ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSizes.defaultSpace),
          child: Column(
            children: [
              /// Brands
              CategoryBrands(category: category),
              const SizedBox(height: AppSizes.spaceBtwItems),

              /// Products
              FutureBuilder(
                future: catController.getCategoryProducts(
                  categoryId: category.id,
                ),
                builder: (context, snapshot) {
                  /// Helper Function: Handle Loader, No Record, OR Error Message
                  final response = AppCloudHelperFunction.checkMultiRecordState(
                    snapshot: snapshot,
                    loader: const AppVerticalProductShimmer(),
                  );
                  if (response != null) return response;

                  /// Record Found!
                  final products = snapshot.data!;

                  return Column(
                    children: [
                      AppSectionHeading(
                        title: 'You might like',
                        onPressed: () => Get.to(
                          () => AllProductsScreen(
                            title: category.name,
                            futureMethod: catController.getCategoryProducts(
                              categoryId: category.id,
                              limit: -1,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSizes.spaceBtwItems),

                      /// Products Grid Layout
                      AppGridlayout(
                        itemCount: products.length,
                        itemBuilder: (_, index) =>
                            VerticalProductCard(product: products[index]),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSizes.spaceBtwItems),
            ],
          ),
        ),
      ],
    );
  }
}
