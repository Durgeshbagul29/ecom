import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecom/common/custom_shapes/containers/circular_container.dart';
import 'package:ecom/common/widgets/shimmers/shimmer.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:ecom/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';

class BrandTopProductImage extends StatelessWidget {
  const BrandTopProductImage({
    super.key,
    required this.image,
  });

  final String image;

  @override
  Widget build(BuildContext context) {
    return CircularContainer(
      height: 100,
      backgroundColor: AppHelperFunctions.isDarkMode(context)
          ? AppColors.darkerGrey
          : AppColors.light,
      margin: const EdgeInsets.only(right: AppSizes.sm),
      padding: const EdgeInsets.all(AppSizes.md),
      child: image.isEmpty
          ? const Icon(Icons.image_not_supported_outlined)
          : image.startsWith('http')
              ? CachedNetworkImage(
                  fit: BoxFit.contain,
                  imageUrl: image,
                  progressIndicatorBuilder: (_, __, ___) =>
                      const AppShimmerEffect(width: 100, height: 100),
                  errorWidget: (_, __, ___) => const Icon(Icons.error),
                )
              : Image(image: AssetImage(image), fit: BoxFit.contain),
    );
  }
}
