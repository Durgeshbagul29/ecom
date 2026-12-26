import 'package:ecom/common/widgets/texts/app_section_heading.dart';
import 'package:ecom/features/shop/controllers/checkout_controller.dart';
import 'package:ecom/features/shop/screens/checkout/widgets/payment_method_icon.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BillingPaymentSection extends StatelessWidget {
  const BillingPaymentSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CheckoutController());

    return Column(
      children: [
        AppSectionHeading(
          title: 'Payment Method',
          buttonTitle: 'Change',
          onPressed: () => controller.selectPaymentMethod(context),
        ),
        const SizedBox(height: AppSizes.spaceBtwItems / 2),
        Obx(() {
          final selected = controller.selectedPaymentMethod.value;

          return Row(
            children: [
              PaymentMethodIcon(
                paymentMethod: selected,
                width: 60,
                height: 38,
              ),
              const SizedBox(width: AppSizes.spaceBtwItems / 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      selected.name,
                      style: Theme.of(context).textTheme.bodyLarge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (selected.subtitle.isNotEmpty)
                      Text(
                        selected.subtitle,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: AppColors.darkGrey),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ],
          );
        }),
      ],
    );
  }
}
