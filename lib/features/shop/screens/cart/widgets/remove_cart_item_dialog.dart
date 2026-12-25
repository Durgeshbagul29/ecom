import 'package:ecom/features/shop/models/cart_item_model.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:ecom/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class RemoveCartItemDialog extends StatelessWidget {
  const RemoveCartItemDialog({
    super.key,
    required this.item,
    required this.onConfirm,
  });

  final CartItemModel item;
  final VoidCallback onConfirm;

  /// Show the remove product confirmation dialog without popping the current screen.
  static Future<void> show({
    required CartItemModel item,
    required VoidCallback onConfirm,
  }) {
    return Get.dialog(
      RemoveCartItemDialog(item: item, onConfirm: onConfirm),
      barrierDismissible: true,
      barrierColor: AppColors.black.withValues(alpha: 0.45),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppHelperFunctions.isDarkMode(context);

    return Dialog(
      backgroundColor: isDark ? AppColors.cardBlack : AppColors.white,
      surfaceTintColor: Colors.transparent,
      elevation: AppSizes.cardElevation,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: AppSizes.defaultSpace,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
        side: BorderSide(
          color: isDark
              ? AppColors.darkerGrey.withValues(alpha: 0.5)
              : AppColors.borderSecondary,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon Badge
            Container(
              width: AppSizes.imagePickerOptionSize,
              height: AppSizes.imagePickerOptionSize,
              decoration: BoxDecoration(
                color: AppColors.error.withValues(
                  alpha: isDark ? 0.18 : 0.1,
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Iconsax.trash,
                color: AppColors.error,
                size: AppSizes.iconMd,
              ),
            ),
            const SizedBox(height: AppSizes.spaceBtwItems),

            // Title
            Text(
              'Remove Product',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSizes.sm),

            // Subtitle
            Text(
              'Are you sure you want to remove this product from your cart?',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: isDark
                    ? AppColors.darkGrey
                    : AppColors.textSecondary,
              ),
            ),

            // Product Preview Pill
            if (item.title.isNotEmpty) ...[
              const SizedBox(height: AppSizes.spaceBtwItems),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.md,
                  vertical: AppSizes.sm,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.surfaceBlack
                      : AppColors.lightGrey,
                  borderRadius: BorderRadius.circular(
                    AppSizes.borderRadiusLg,
                  ),
                  border: Border.all(
                    color: isDark
                        ? AppColors.darkerGrey.withValues(alpha: 0.4)
                        : AppColors.borderSecondary,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if ((item.brandName ?? '').isNotEmpty) ...[
                      const SizedBox(height: AppSizes.xs),
                      Text(
                        item.brandName!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: isDark
                                  ? AppColors.darkGrey
                                  : AppColors.textSecondary,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
            ],

            const SizedBox(height: AppSizes.lg),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSizes.md,
                      ),
                      side: BorderSide(
                        color: isDark
                            ? AppColors.darkerGrey
                            : AppColors.borderPrimary,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppSizes.buttonRadius,
                        ),
                      ),
                      foregroundColor: isDark
                          ? AppColors.white
                          : AppColors.textPrimary,
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(width: AppSizes.spaceBtwItems),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      onConfirm();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.error,
                      foregroundColor: AppColors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSizes.md,
                      ),
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppSizes.buttonRadius,
                        ),
                      ),
                    ),
                    child: const Text(
                      'Remove',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
