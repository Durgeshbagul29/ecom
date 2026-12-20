import 'package:ecom/common/widgets/icons/app_circular_icon.dart';
import 'package:ecom/features/shop/controllers/product/favourites_controller.dart';
import 'package:ecom/features/shop/models/product_model.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class FavouriteIcon extends StatelessWidget {
  const FavouriteIcon({
    super.key,
    required this.productId,
    this.product,
  });

  final String productId;
  final ProductModel? product;

  @override
  Widget build(BuildContext context) {
    final controller = FavouritesController.instance;

    return Obx(() {
      final isFavourite = controller.isFavourite(productId);
      return AppCircularIcon(
        icon: isFavourite ? Iconsax.heart5 : Iconsax.heart,
        color: isFavourite ? AppColors.error : null,
        onPressed: () => controller.toggleFavouriteProduct(
          productId,
          product: product,
        ),
      );
    });
  }
}
