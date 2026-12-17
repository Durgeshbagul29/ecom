import 'package:ecom/common/widgets/layouts/grid_layout.dart';
import 'package:ecom/common/widgets/products_cart/vertical_product_card.dart';
import 'package:ecom/features/shop/controllers/product/all_product_controller.dart';
import 'package:ecom/features/shop/models/product_model.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class SortableProducts extends StatelessWidget {
  const SortableProducts({super.key, required this.products,});

  final List<ProductModel> products;

  @override
  Widget build(BuildContext context) {
    /// Initialize controller for managing product sorting 
    final productController = Get.put(AllProductController());
    productController.assignProducts(products);
    
    return Column(
      children: [
        /// Dropdown List
        DropdownButtonFormField(
          decoration: const InputDecoration(
            prefixIcon: Icon(Iconsax.sort),
          ),
          onChanged: (value) {
            // Sort products based on the selected option
            productController.sortProducts(value.toString());    
          },
          initialValue: productController.salectedSortOption.value,
          items: ['Name', 'Higher Price', 'Lower Price', 'Sale', 'Newest', 'Popularity']
              .map((option) => DropdownMenuItem(
              value: option,
              child: Text(option))).toList(),
        ),
        const SizedBox(height: AppSizes.spaceBtwSections),

        /// All Sorted Products
        Obx(() =>  AppGridlayout(itemCount: productController.products.length, itemBuilder: (_, index) => VerticalProductCard(product: productController.products[index])))
      ],
    );
  }
}
