import 'package:ecom/common/custom_shapes/containers/circular_container.dart';
import 'package:ecom/features/shop/controllers/checkout_controller.dart';
import 'package:ecom/features/shop/models/payment_method_model.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:ecom/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

/// Displays either a PNG logo asset or a styled vector icon for a payment method.
class PaymentMethodIcon extends StatelessWidget {
  const PaymentMethodIcon({
    super.key,
    required this.paymentMethod,
    this.width = 56,
    this.height = 40,
  });

  final PaymentMethodModel paymentMethod;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final isDark = AppHelperFunctions.isDarkMode(context);
    final accentColor = paymentMethod.iconColor ?? AppColors.primary;

    if (paymentMethod.hasImage) {
      return CircularContainer(
        width: width,
        height: height,
        radius: AppSizes.borderRadiusMd,
        backgroundColor: isDark ? AppColors.light : AppColors.white,
        padding: const EdgeInsets.all(AppSizes.sm),
        child: Image(
          image: AssetImage(paymentMethod.image),
          fit: BoxFit.contain,
        ),
      );
    }

    return CircularContainer(
      width: width,
      height: height,
      radius: AppSizes.borderRadiusMd,
      backgroundColor: accentColor.withValues(alpha: isDark ? 0.2 : 0.12),
      padding: const EdgeInsets.all(AppSizes.sm),
      child: Icon(
        paymentMethod.icon ?? Iconsax.card,
        color: accentColor,
        size: AppSizes.iconMd,
      ),
    );
  }
}

class PaymentTile extends StatelessWidget {
  const PaymentTile({super.key, required this.paymentMethod});

  final PaymentMethodModel paymentMethod;

  @override
  Widget build(BuildContext context) {
    final controller = CheckoutController.instance;
    final isDark = AppHelperFunctions.isDarkMode(context);

    return Obx(() {
      final isSelected =
          controller.selectedPaymentMethod.value.id == paymentMethod.id;
      final isLoading =
          controller.loadingPaymentId.value == paymentMethod.id;
      final isBusy = controller.isProcessingSelection;

      final borderColor = (isSelected || isLoading)
          ? AppColors.primary
          : (isDark ? AppColors.darkerGrey : AppColors.borderPrimary);

      final backgroundColor = (isSelected || isLoading)
          ? AppColors.primary.withValues(alpha: isDark ? 0.14 : 0.06)
          : (isDark ? AppColors.surfaceBlack : AppColors.white);

      return AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: isBusy && !isLoading ? 0.55 : 1.0,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isBusy
                ? null
                : () => controller.choosePaymentMethod(context, paymentMethod),
            borderRadius: BorderRadius.circular(AppSizes.cardRadiusMd),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.md,
                vertical: AppSizes.sm + 4,
              ),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(AppSizes.cardRadiusMd),
                border: Border.all(
                  color: borderColor,
                  width: (isSelected || isLoading) ? 1.5 : 1.0,
                ),
              ),
              child: Row(
                children: [
                  PaymentMethodIcon(paymentMethod: paymentMethod),
                  const SizedBox(width: AppSizes.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          paymentMethod.name,
                          style: Theme.of(context).textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (paymentMethod.subtitle.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            isLoading
                                ? 'Selecting payment method...'
                                : paymentMethod.subtitle,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: isLoading
                                      ? AppColors.primary
                                      : AppColors.darkGrey,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSizes.sm),
                  _PaymentTrailingIndicator(
                    isLoading: isLoading,
                    isSelected: isSelected,
                    isDark: isDark,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}

class _PaymentTrailingIndicator extends StatelessWidget {
  const _PaymentTrailingIndicator({
    required this.isLoading,
    required this.isSelected,
    required this.isDark,
  });

  final bool isLoading;
  final bool isSelected;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          color: AppColors.primary,
        ),
      );
    }

    if (isSelected) {
      return const Icon(
        Iconsax.tick_circle5,
        color: AppColors.primary,
        size: 22,
      );
    }

    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isDark ? AppColors.darkGrey : AppColors.borderPrimary,
          width: 1.5,
        ),
      ),
    );
  }
}
