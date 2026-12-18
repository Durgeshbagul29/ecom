import 'package:ecom/common/widgets/layouts/grid_layout.dart';
import 'package:ecom/common/widgets/shimmers/shimmer.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:flutter/material.dart';

class AppBrandsShimmer extends StatelessWidget {
  const AppBrandsShimmer({
    super.key,
    this.itemCount = 4,
  });

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return AppGridlayout(
      mainAxisExtent: AppSizes.brandCardHeight,
      itemCount: itemCount,
      itemBuilder: (_, __) => const AppShimmerEffect(
        width: double.infinity,
        height: AppSizes.brandCardHeight,
      ),
    );
  }
}
