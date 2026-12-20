import 'package:ecom/common/widgets/shimmers/shimmer.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:flutter/material.dart';

class AppListTileShimmer extends StatelessWidget {
  const AppListTileShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        AppShimmerEffect(
          width: AppSizes.imgSm,
          height: AppSizes.imgSm,
          shape: BoxShape.circle,
        ),
        SizedBox(width: AppSizes.spaceBtwItems),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppShimmerEffect(
                width: AppSizes.imgLg,
                height: AppSizes.md,
              ),
              SizedBox(height: AppSizes.spaceBtwItems / 2),
              AppShimmerEffect(
                width: AppSizes.imgMd,
                height: AppSizes.fontSizeXs,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
