import 'package:ecom/common/custom_shapes/containers/circular_container.dart';
import 'package:ecom/features/shop/models/payment_method_model.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:ecom/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

class PaymentMethodIcon extends StatelessWidget {
  const PaymentMethodIcon({
    super.key,
    required this.paymentMethod,
    this.width = 48,
    this.height = 36,
  });

  final PaymentMethodModel paymentMethod;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final isDark = AppHelperFunctions.isDarkMode(context);
    final accent = paymentMethod.iconColor ?? AppColors.primary;

    return CircularContainer(
      width: width,
      height: height,
      radius: AppSizes.borderRadiusMd,
      backgroundColor: paymentMethod.hasImage
          ? (isDark ? AppColors.light : AppColors.white)
          : accent.withValues(alpha: isDark ? 0.2 : 0.12),
      padding: const EdgeInsets.all(AppSizes.xs + 2),
      child: paymentMethod.hasImage
          ? Image(image: AssetImage(paymentMethod.image), fit: BoxFit.contain)
          : Icon(
              paymentMethod.icon ?? Iconsax.card,
              color: accent,
              size: AppSizes.iconMd - 2,
            ),
    );
  }
}
