import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:flutter/material.dart';

/// Displays either a cached network image or an asset image for full-screen viewing.
class ViewerImageContent extends StatelessWidget {
  const ViewerImageContent({
    super.key,
    required this.imageUrl,
    this.isNetwork = false,
    this.fit = BoxFit.contain,
    this.width = double.infinity,
  });

  final String imageUrl;
  final bool isNetwork;
  final BoxFit fit;
  final double? width;

  @override
  Widget build(BuildContext context) {
    if (isNetwork) {
      return CachedNetworkImage(
        imageUrl: imageUrl,
        fit: fit,
        width: width,
        progressIndicatorBuilder: (_, __, ___) => const Center(
          child: CircularProgressIndicator(
            color: AppColors.primary,
            strokeWidth: AppSizes.cardElevation,
          ),
        ),
        errorWidget: (_, __, ___) => const Icon(
          Icons.broken_image,
          color: AppColors.darkGrey,
          size: AppSizes.imgXl,
        ),
      );
    }

    return Image.asset(
      imageUrl,
      fit: fit,
      width: width,
    );
  }
}
