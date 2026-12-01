import 'package:ecom/common/widgets/shimmers/shimmer.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:flutter/material.dart';

class AppCategoryShimmer extends StatelessWidget {
  const AppCategoryShimmer({
    super.key,
    this.itemCount = 8,
  });

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.imgMd,
      child: ListView.separated(
        shrinkWrap: true,
        itemCount: itemCount,
        scrollDirection: Axis.horizontal,
        separatorBuilder: (_, __) => const SizedBox(width: AppSizes.spaceBtwItems),
        itemBuilder: (_, __) {
          return const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Image
              AppShimmerEffect(
                width: AppSizes.imgSm,
                height: AppSizes.imgSm,
                shape: BoxShape.circle,
              ),
              SizedBox(height: AppSizes.spaceBtwItems / 2),

              /// Text
              AppShimmerEffect(width: AppSizes.imgSm, height: AppSizes.sm),
            ],
          );
        },
      ),
    );
  }
}
