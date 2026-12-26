import 'package:ecom/features/shop/controllers/checkout_controller.dart';
import 'package:ecom/features/shop/models/payment_method_model.dart';
import 'package:ecom/features/shop/screens/checkout/widgets/payment_method_icon.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class PaymentTile extends StatelessWidget {
  const PaymentTile({super.key, required this.paymentMethod});

  final PaymentMethodModel paymentMethod;

  @override
  Widget build(BuildContext context) {
    final controller = CheckoutController.instance;

    return Obx(() {
      final isSelected =
          controller.selectedPaymentMethod.value.id == paymentMethod.id;
      final isLoading = controller.loadingPaymentId.value == paymentMethod.id;
      final isBusy = controller.isProcessingSelection;

      return Material(
        color: Colors.transparent,
        child: ListTile(
          dense: true,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.borderRadiusMd),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSizes.sm + 4,
            vertical: AppSizes.xs,
          ),
          onTap: isBusy
              ? null
              : () => controller.choosePaymentMethod(context, paymentMethod),
          leading: PaymentMethodIcon(paymentMethod: paymentMethod),
          title: Text(
            paymentMethod.name,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          subtitle: paymentMethod.subtitle.isNotEmpty
              ? Text(
                  isLoading ? 'Selecting...' : paymentMethod.subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isLoading ? AppColors.primary : AppColors.darkGrey,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                )
              : null,
          trailing: SizedBox(
            width: 28,
            height: 28,
            child: Center(
              child: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.primary,
                      ),
                    )
                  : isSelected
                  ? const Icon(
                      Iconsax.tick_circle5,
                      color: AppColors.primary,
                      size: 22,
                    )
                  : const Icon(Iconsax.arrow_right_34, size: 18),
            ),
          ),
        ),
      );
    });
  }
}
