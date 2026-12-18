import 'package:ecom/common/widgets/appbar/appbar.dart';
import 'package:ecom/common/widgets/layouts/grid_layout.dart';
import 'package:ecom/common/widgets/shimmers/brands_shimmer.dart';
import 'package:ecom/common/widgets/texts/app_section_heading.dart';
import 'package:ecom/features/shop/controllers/product/brand_controller.dart';
import 'package:ecom/features/shop/screens/brands/brand_products.dart';
import 'package:ecom/features/shop/screens/store/widgets/brand_card.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AllBrandsScreen extends StatelessWidget {
  const AllBrandsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final brandController = BrandController.instance;

    return Scaffold(
      appBar: CustomAppBar(title: Text('All Brands'), showBackArrow: true),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.defaultSpace),
          child: Column(
            children: [
              /// Heading
              const AppSectionHeading(title: 'Brands', showActionButton: false),
              const SizedBox(height: AppSizes.spaceBtwItems),

              /// Grid Layout of All Available Brands
              Obx(() {
                if (brandController.isLoading.value) return const AppBrandsShimmer();

                if (brandController.feacturedBrands.isEmpty) {
                  return Center(
                    child: Text(
                      'No Data Found!',
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium!.apply(color: Colors.white),
                    ),
                  );
                }

                return AppGridlayout(
                  itemCount: brandController.allBrands.length,
                  mainAxisExtent: 70,
                  itemBuilder: (_, index) {
                    final brands = brandController.allBrands[index];

                    return BrandCard(
                      showBorder: true,
                      onTap: () => Get.to(() => BrandProductsScreen(brand: brands)),
                      brand: brands,
                    );
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
