import 'package:ecom/common/custom_shapes/containers/circular_container.dart';
import 'package:ecom/common/widgets/shimmers/boxes_shimmer.dart';
import 'package:ecom/features/shop/controllers/product/brand_controller.dart';
import 'package:ecom/features/shop/models/category_model.dart';
import 'package:ecom/features/shop/screens/store/widgets/brand_card.dart';
import 'package:ecom/features/shop/screens/store/widgets/brand_show_case.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:ecom/utils/helpers/cloud_helpers.dart';
import 'package:flutter/material.dart';

class CategoryBrands extends StatelessWidget {
  const CategoryBrands({super.key, required this.category});

  final CategoryModel category;

  @override
  Widget build(BuildContext context) {
    final brandController = BrandController.instance;

    return FutureBuilder(
      future: brandController.getBrandsForCategory(category.id),
      builder: (context, snapshot) {
        /// Handle Loader, No Records, OR Error Message
        const loader = Column(
          children: [
            AppBrandShowcaseShimmer(),
            AppBrandShowcaseShimmer(),
          ],
        );

        final widget = AppCloudHelperFunction.checkMultiRecordState(
          snapshot: snapshot,
          loader: loader,
        );

        if (widget != null) return widget;

        // Record Found
        final brands = snapshot.data!;

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: brands.length,
          itemBuilder: (_, index) {
            final brand = brands[index];

            return FutureBuilder(
              future: brandController.getBrandProducts(
                brandId: brand.id,
                limit: 3,
              ),
              builder: (context, productSnapshot) {
                /// Handle Loader, No Record OR Error Message
                final productLoader = CircularContainer(
                  shadowBorder: true,
                  backgroundColor: Colors.transparent,
                  borderColor: AppColors.darkGrey,
                  padding: const EdgeInsets.all(AppSizes.md),
                  margin: const EdgeInsets.only(bottom: AppSizes.spaceBtwItems),
                  child: Column(
                    children: [
                      BrandCard(showBorder: false, brand: brand),
                      const SizedBox(height: AppSizes.spaceBtwItems),
                      const AppBoxesShimmer(),
                    ],
                  ),
                );

                final widget = AppCloudHelperFunction.checkMultiRecordState(
                  snapshot: productSnapshot,
                  loader: productLoader,
                );

                if (widget != null) return widget;

                // Record found
                final products = productSnapshot.data!;

                return AppBrandShowcase(
                  images: products.map((prod) => prod.thumbnail).toList(),
                  brand: brand,
                );
              },
            );
          },
        );
      },
    );
  }
}
