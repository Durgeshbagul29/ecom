import 'package:ecom/common/widgets/images_design/app_circular_iamge.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:ecom/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';

class AppVerticalImageText extends StatelessWidget {
  const AppVerticalImageText({
    super.key,
    required this.image,
    required this.title,
    this.textColor = AppColors.white,
    this.isNetworkImage = true,
    this.backgroundColor,
    this.overlayColor,
    this.fit = BoxFit.cover,
    this.padding = AppSizes.sm,
    this.onTap,
  });

  final String image, title;
  final Color textColor;
  final Color? backgroundColor;
  final Color? overlayColor;
  final bool isNetworkImage;
  final BoxFit fit;
  final double padding;
  final void Function()? onTap;

  @override
  Widget build(BuildContext context) {
    // Dark Mode variable
    final isDark = AppHelperFunctions.isDarkMode(context);

    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(right: AppSizes.spaceBtwItems),
        child: Column(
          children: [
            // Circular Icon
            AppCircularImage(
              image: image,
              fit: fit,
              padding: padding,
              width: 56,
              height: 56,
              isNetworkingImage: isNetworkImage,
              overlayColor: overlayColor,
              backgroundColor: backgroundColor ??
                  (isDark
                      ? AppColors.cardBlack.withValues(alpha: 0.9)
                      : AppColors.white.withValues(alpha: 0.9)),
            ),

            // Category Text
            const SizedBox(height: AppSizes.spaceBtwItems / 2),
            SizedBox(
              width: 55,
              child: Text(
                title,
                style: Theme.of(context)
                    .textTheme
                    .labelMedium!
                    .apply(color: textColor),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}