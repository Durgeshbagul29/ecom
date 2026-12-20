import 'package:ecom/common/custom_shapes/containers/circular_container.dart';
import 'package:ecom/common/widgets/shimmers/list_tile_shimmer.dart';
import 'package:ecom/common/widgets/shimmers/shimmer.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:flutter/material.dart';

class AppBoxesShimmer extends StatelessWidget {
  const AppBoxesShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: AppShimmerEffect(
            width: double.infinity,
            height: 100,
            radius: AppSizes.cardRadiusLg,
          ),
        ),
        SizedBox(width: AppSizes.sm),
        Expanded(
          child: AppShimmerEffect(
            width: double.infinity,
            height: 100,
            radius: AppSizes.cardRadiusLg,
          ),
        ),
        SizedBox(width: AppSizes.sm),
        Expanded(
          child: AppShimmerEffect(
            width: double.infinity,
            height: 100,
            radius: AppSizes.cardRadiusLg,
          ),
        ),
      ],
    );
  }
}

class AppBrandShowcaseShimmer extends StatelessWidget {
  const AppBrandShowcaseShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return CircularContainer(
      shadowBorder: true,
      backgroundColor: Colors.transparent,
      borderColor: AppColors.darkGrey,
      padding: const EdgeInsets.all(AppSizes.md),
      margin: const EdgeInsets.only(bottom: AppSizes.spaceBtwItems),
      child: const Column(
        children: [
          Padding(
            padding: EdgeInsets.all(AppSizes.sm),
            child: AppListTileShimmer(),
          ),
          SizedBox(height: AppSizes.spaceBtwItems),
          AppBoxesShimmer(),
        ],
      ),
    );
  }
}
