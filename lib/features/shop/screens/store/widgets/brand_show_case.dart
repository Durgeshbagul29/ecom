import 'package:ecom/common/custom_shapes/containers/circular_container.dart';
import 'package:ecom/features/shop/models/brand_model.dart';
import 'package:ecom/features/shop/screens/brands/brand_products.dart';
import 'package:ecom/features/shop/screens/store/widgets/brand_card.dart';
import 'package:ecom/features/shop/screens/store/widgets/brand_top_product_image.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/sizes.dart';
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
                    .map((img) => Expanded(child: BrandTopProductImage(image: img)))
                    .toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
