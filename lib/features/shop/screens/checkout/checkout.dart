import 'package:ecom/common/custom_shapes/containers/circular_container.dart';
import 'package:ecom/common/widgets/appbar/appbar.dart';
import 'package:ecom/common/widgets/products_cart/coupon_code.dart';
import 'package:ecom/features/shop/controllers/order_controller.dart';
import 'package:ecom/features/shop/controllers/product/cart_controller.dart';
import 'package:ecom/features/shop/screens/cart/widgets/cart_product_items.dart';
import 'package:ecom/features/shop/screens/checkout/widgets/billing_amount_section.dart';
import 'package:ecom/features/shop/screens/checkout/widgets/billing_payment_section.dart';
import 'package:ecom/features/shop/screens/checkout/widgets/delivery_address_section.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:ecom/utils/helpers/helper_functions.dart';
import 'package:ecom/utils/helpers/pricing_calculator.dart';
import 'package:ecom/utils/popups/loaders.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = AppHelperFunctions.isDarkMode(context);
    final cartController = CartController.instance;
    final orderController = OrderController.instance;

    return Scaffold(
      appBar: CustomAppBar(
        title: Text(
          'Order Peview',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        showBackArrow: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.defaultSpace),
          child: Column(
            children: [
              /// Selected Products List
              CartProductItems(showAddRemoveButtons: false),
              const SizedBox(height: AppSizes.spaceBtwSections),

              /// Coupon TextField
              CouponCode(),
              const SizedBox(height: AppSizes.spaceBtwSections),

              /// Billing Section
              CircularContainer(
                shadowBorder: true,
                padding: const EdgeInsets.all(AppSizes.md),
                backgroundColor: isDark ? AppColors.black : AppColors.white,
                child: Column(
                  children: [
                    /// Pricing
                    BillingAmountSection(),
                    const SizedBox(height: AppSizes.spaceBtwItems),

                    /// Divider
                    const Divider(),
                    const SizedBox(height: AppSizes.spaceBtwItems / 2),

                    /// Payment Methods
                    BillingPaymentSection(),
                    const SizedBox(height: AppSizes.spaceBtwItems),

                    /// Delivery Addresses
                    DeliveryAddressSection(),
                    const SizedBox(height: AppSizes.spaceBtwItems / 2),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.defaultSpace,
            vertical: AppSizes.xs,
          ),
          child: Obx(() {
            final subTotal = cartController.totalcartPrice.value;
            final totalAmount = AppPricingCalculator.calculateTotalPrice(
              subTotal,
              'IN',
            );
            final isProcessing = orderController.isProcessing.value;

            return ElevatedButton(
              onPressed: isProcessing
                  ? null
                  : subTotal > 0
                  ? () => orderController.processOrder(totalAmount)
                  : () => AppLoaders.warningSnackBar(
                      title: 'Empty Cart',
                      message: 'Add item in the cart for order to proceed.',
                    ),
              child: Text('Checkout ₹$totalAmount'),
            );
          }),
        ),
      ),
    );
  }
}
