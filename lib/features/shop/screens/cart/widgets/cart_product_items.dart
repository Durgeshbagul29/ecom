import 'package:ecom/common/widgets/products_cart/cart_item.dart';
import 'package:ecom/common/widgets/texts/product_price_text.dart';
import 'package:ecom/features/shop/controllers/product/cart_controller.dart';
import 'package:ecom/features/shop/screens/cart/widgets/product_quantity_add_remove.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CartProductItems extends StatelessWidget {
  const CartProductItems({super.key, this.showAddRemoveButtons = true});

  final bool showAddRemoveButtons;

  @override
  Widget build(BuildContext context) {
    final cartController = CartController.instance;

    return Obx(
      () => ListView.separated(
        shrinkWrap: true, // Take space or height of it's children's
        physics: const NeverScrollableScrollPhysics(),
        separatorBuilder: (_, __) =>
            const SizedBox(height: AppSizes.spaceBtwSections),
        itemCount: cartController.cartItems.length,
        itemBuilder: (_, index) => Obx(() {
          // Get single product
          final item = cartController.cartItems[index];

          return Column(
            children: [
              /// Cart Item
              CartItem(cartItem: item),

              const SizedBox(height: AppSizes.spaceBtwItems),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      /// Extra Space
                      const SizedBox(width: 70),

                      /// Add Remove Buttons or Quantity & Unit Price
                      if (showAddRemoveButtons)
                        ProductQuantityAddRemove(
                          quantity: item.quantity,
                          add: () => cartController.addOneToCart(item),
                          remove: () => cartController.removeOneFromCart(item),
                        )
                      else
                        Text(
                          'Qty: ${item.quantity} × ₹${item.price.toStringAsFixed(2)}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                    ],
                  ),

                  /// Product total price
                  ProductPriceText(
                    price: (item.price * item.quantity).toStringAsFixed(2),
                  ),
                ],
              ),
            ],
          );
        }),
      ),
    );
  }
}
