import 'package:ecom/common/widgets/appbar/appbar.dart';
import 'package:ecom/common/widgets/products_cart/sortable_products.dart';
import 'package:ecom/common/widgets/shimmers/vertical_product_shimmer.dart';
import 'package:ecom/features/shop/controllers/product/brand_controller.dart';
import 'package:ecom/features/shop/models/brand_model.dart';
import 'package:ecom/features/shop/screens/store/widgets/brand_card.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:ecom/utils/helpers/cloud_helpers.dart';
import 'package:flutter/material.dart';

class BrandProductsScreen extends StatelessWidget {
  const BrandProductsScreen({super.key, required this.brand});

  final BrandModel brand;

  @override
  Widget build(BuildContext context) {
    // Brand Controller Instance 
    final brandController = BrandController.instance;
    
    return Scaffold(
      appBar: CustomAppBar(title: Text(brand.name), showBackArrow: true),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.defaultSpace),
            child: Column(
              children: [
                /// Brand Details
                BrandCard(showBorder: true, brand: brand),
                const SizedBox(height: AppSizes.spaceBtwSections),

                /// Brand Products
                FutureBuilder(
                  future: brandController.getBrandProducts(brandId: brand.id),
                  builder: (context, snapshot) {
                    /// Handle Loader, No Reacords and Error Message State
                    const loader = AppVerticalProductShimmer();
                    final widget = AppCloudHelperFunction.checkMultiRecordState(snapshot: snapshot, loader: loader);
                    if (widget != null) return widget;

                    /// Record Found
                    final brandProducts = snapshot.data!;
                    return SortableProducts(products: brandProducts);
                  }
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
