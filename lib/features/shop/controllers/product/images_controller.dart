import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecom/features/shop/models/product_model.dart';
import 'package:ecom/utils/constants/images.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ImagesController extends GetxController {
  static ImagesController get instance => Get.find();

  // Variables
  RxString selectedProductImage = ''.obs;

  // Get All Images from product and variations
  List<String> getAllProductImages(ProductModel product) {
    // Use set to add unique images only
    Set<String> images = {};

    // Load thumbnail image
    if (product.thumbnail.isNotEmpty) {
      images.add(product.thumbnail);
    }

    // Get all images from product model if not null
    if (product.images != null) {
      images.addAll(product.images!.where((img) => img.isNotEmpty));
    }

    // Get all images from product variations if not null
    if (product.productVariations != null &&
        product.productVariations!.isNotEmpty) {
      images.addAll(
        product.productVariations!
            .map((variation) => variation.image)
            .where((img) => img.isNotEmpty),
      );
    }

    // Assign first available image as Selected Image
    selectedProductImage.value = images.isNotEmpty ? images.first : '';

    return images.toList();
  }

  /// Shows Images Popup
  void showEnlargedImage(String image) {
    Get.to(
      fullscreenDialog: true,
      () => Dialog.fullscreen(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: AppSizes.defaultSpace * 2,
                horizontal: AppSizes.defaultSpace,
              ),
              child: image.startsWith('http')
                  ? CachedNetworkImage(imageUrl: image)
                  : Image.asset(
                      image.isEmpty ? AppImages.noProductImage : image,
                    ),
            ),
            const SizedBox(height: AppSizes.spaceBtwSections),
            Align(
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                width: 150,
                child: OutlinedButton(
                  onPressed: () => Get.back(),
                  child: const Text('Close'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
