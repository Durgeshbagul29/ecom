import 'package:ecom/common/widgets/layouts/grid_layout.dart';
import 'package:ecom/common/widgets/shimmers/shimmer.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:flutter/material.dart';

class AppVerticalProductShimmer extends StatelessWidget {
  const AppVerticalProductShimmer({
    super.key,
    this.itemCount = 4,
  });

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return AppGridlayout(
      itemCount: itemCount,
      itemBuilder: (_, __) => const SizedBox(
        width: AppSizes.brandCardWidth,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Image
            AppShimmerEffect(
              width: double.infinity,
              height: AppSizes.productImageHeight,
              radius: AppSizes.productImageRadius,
            ),
            SizedBox(height: AppSizes.spaceBtwItems),

            /// Title
            AppShimmerEffect(
              width: AppSizes.productImageHeight,
              height: AppSizes.md,
            ),
            SizedBox(height: AppSizes.spaceBtwItems / 2),

            /// Brand
            AppShimmerEffect(
              width: AppSizes.productImageSize,
              height: AppSizes.md,
            ),
            Spacer(),

            /// Price & Add button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AppShimmerEffect(
                  width: AppSizes.imgMd,
                  height: AppSizes.buttonHeight,
                ),
                AppShimmerEffect(
                  width: AppSizes.loadingIndicator,
                  height: AppSizes.loadingIndicator,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
