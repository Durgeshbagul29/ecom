import 'package:ecom/common/widgets/shimmers/shimmer.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:flutter/material.dart';

class AppHorizontalProductShimmer extends StatelessWidget {
  const AppHorizontalProductShimmer({
    super.key,
    this.itemCount = 4,
  });

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.spaceBtwSections),
      height: AppSizes.productImageSize,
      child: ListView.separated(
        itemCount: itemCount,
        shrinkWrap: true,
        scrollDirection: Axis.horizontal,
        separatorBuilder: (context, index) =>
            const SizedBox(width: AppSizes.spaceBtwItems),
        itemBuilder: (_, __) => const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            /// Image
            AppShimmerEffect(
              width: AppSizes.productImageSize,
              height: AppSizes.productImageSize,
            ),
            SizedBox(width: AppSizes.spaceBtwItems),

            /// Text
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: AppSizes.spaceBtwItems / 2),
                AppShimmerEffect(width: AppSizes.imgXl, height: AppSizes.md),
                SizedBox(height: AppSizes.spaceBtwItems / 2),
                AppShimmerEffect(width: AppSizes.imgLg, height: AppSizes.md),
                SizedBox(height: AppSizes.spaceBtwItems / 2),
                AppShimmerEffect(width: AppSizes.imgMd, height: AppSizes.md),
                Spacer(),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
