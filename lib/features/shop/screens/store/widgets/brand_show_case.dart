import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecom/common/custom_shapes/containers/circular_container.dart';
import 'package:ecom/common/widgets/shimmers/shimmer.dart';
import 'package:ecom/features/shop/models/brand_model.dart';
import 'package:ecom/features/shop/screens/brands/brand_products.dart';
import 'package:ecom/features/shop/screens/store/widgets/brand_card.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:ecom/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AppBrandShowcase extends StatelessWidget {
  const AppBrandShowcase({
    super.key,
    required this.images,
    required this.brand,
  });

  final BrandModel brand;
  final List<String> images;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.spaceBtwItems),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Get.to(() => BrandProductsScreen(brand: brand)),
        child: CircularContainer(
          shadowBorder: true,
          backgroundColor: Colors.transparent,
          borderColor: AppColors.darkGrey,
          padding: const EdgeInsets.all(AppSizes.md),
          child: Column(
            children: [
              /// Brand with products count
              BrandCard(showBorder: false, brand: brand),
              const SizedBox(height: AppSizes.spaceBtwItems),

              /// Top 3 images of Brand
              Row(
                /// Map of all images which is top products
                children: images
                    .map((img) => brandTopProductImageWidget(img, context))
                    .toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget brandTopProductImageWidget(String image, context) {
    return Expanded(
      child: CircularContainer(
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
      ),
    );
  }
}
