import 'package:ecom/common/custom_shapes/containers/circular_container.dart';
import 'package:ecom/common/widgets/shimmers/shimmer.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:ecom/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';

class AppAddressShimmer extends StatelessWidget {
  const AppAddressShimmer({
    super.key,
    this.itemCount = 3,
  });

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    final isDark = AppHelperFunctions.isDarkMode(context);

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      itemBuilder: (_, __) => CircularContainer(
        width: double.infinity,
        shadowBorder: true,
        backgroundColor: Colors.transparent,
        borderColor: isDark ? AppColors.darkerGrey : AppColors.grey,
        padding: const EdgeInsets.all(AppSizes.md),
        margin: const EdgeInsets.only(bottom: AppSizes.spaceBtwItems),
        child: const Stack(
          children: [
            Positioned(
              right: 5,
              top: 0,
              child: AppShimmerEffect(
                width: AppSizes.iconMd,
                height: AppSizes.iconMd,
                shape: BoxShape.circle,
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(right: AppSizes.xl),
                  child: AppShimmerEffect(
                    width: 150,
                    height: AppSizes.fontSizeLg,
                    radius: AppSizes.xs,
                  ),
                ),
                SizedBox(height: AppSizes.sm),
                AppShimmerEffect(
                  width: 115,
                  height: AppSizes.fontSizeSm,
                  radius: AppSizes.xs,
                ),
                SizedBox(height: AppSizes.sm),
                AppShimmerEffect(
                  width: double.infinity,
                  height: AppSizes.fontSizeSm,
                  radius: AppSizes.xs,
                ),
                SizedBox(height: AppSizes.xs),
                AppShimmerEffect(
                  width: 190,
                  height: AppSizes.fontSizeSm,
                  radius: AppSizes.xs,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
