import 'package:ecom/features/shop/controllers/product/cart_controller.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:ecom/utils/helpers/pricing_calculator.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BillingAmountSection extends StatelessWidget {
  const BillingAmountSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cartController = CartController.instance;

    return Obx(() {
      final subTotal = cartController.totalcartPrice.value;
      final shippingFee = AppPricingCalculator.calculateShippingCost(
        subTotal,
        'IN',
      );
      final taxFee = AppPricingCalculator.calculateTax(subTotal, 'IN');
      final orderTotal = AppPricingCalculator.calculateTotalPrice(
        subTotal,
        'IN',
      );

      return Column(
        children: [
          /// Subtotal
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Subtotal', style: Theme.of(context).textTheme.bodyMedium),
              Text(
                '₹${subTotal.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
          const SizedBox(height: AppSizes.spaceBtwItems / 2),

          /// Shipping Fee
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Shipping Fee',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              Text(
                '₹$shippingFee',
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ],
          ),
          const SizedBox(height: AppSizes.spaceBtwItems / 2),

          /// Tax Fee
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Tax Fee', style: Theme.of(context).textTheme.bodyMedium),
              Text('₹$taxFee', style: Theme.of(context).textTheme.labelLarge),
            ],
          ),
          const SizedBox(height: AppSizes.spaceBtwItems / 2),

          /// Order Total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Order Total',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              Text(
                '₹${orderTotal.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ],
      );
    });
  }
}