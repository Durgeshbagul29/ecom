import 'package:ecom/common/widgets/appbar/appbar.dart';
import 'package:ecom/common/widgets/appbar/tab_bar.dart';
import 'package:ecom/common/widgets/layouts/grid_layout.dart';
import 'package:ecom/common/widgets/products_cart/cart_menu_icon.dart';
import 'package:ecom/common/widgets/texts/app_section_heading.dart';
import 'package:ecom/features/shop/controllers/category_controller.dart';
import 'package:ecom/features/shop/screens/brands/all_brands.dart';
import 'package:ecom/features/shop/screens/brands/brand_products.dart';
import 'package:ecom/features/shop/screens/home/widgets/app_search_bar.dart';
import 'package:ecom/features/shop/screens/store/widgets/brand_card.dart';
import 'package:ecom/features/shop/screens/store/widgets/category_tab.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:ecom/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StoreScreen extends StatelessWidget {
  const StoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    /// Dark Mode Variable
    final isDark = AppHelperFunctions.isDarkMode(context);
    final categoryController = Get.put(CategoryController());

    return Obx(() {
      final categories = categoryController.featuredCategories;

      if (categoryController.isLoading.value && categories.isEmpty) {
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      }

      if (categories.isEmpty) {
        return Scaffold(
          appBar: CustomAppBar(
            title: Text('Store', style: Theme.of(context).textTheme.headlineMedium),
            actions: [
              MyCartCounterIcon(
                iconColor: Theme.of(context).primaryColor,
                onPressed: () {},
              ),
            ],
          ),
          body: const Center(child: Text('No Categories Found!')),
        );
      }

      return DefaultTabController(
        key: ValueKey(categories.length),
        length: categories.length,
        child: Scaffold(
          appBar: CustomAppBar(
            title: Text('Store', style: Theme.of(context).textTheme.headlineMedium),
            actions: [
              MyCartCounterIcon(
                iconColor: Theme.of(context).primaryColor,
                onPressed: () {},
              ),
            ],
          ),
          body: NestedScrollView(
            headerSliverBuilder: (_, innerBoxIsScrolled) {
              return [
                SliverAppBar(
                  automaticallyImplyLeading: false,
                  pinned: true,
                  floating: true,
                  backgroundColor: isDark ? AppColors.charcoalBlack : AppColors.white,
                  expandedHeight: 390,

                  flexibleSpace: Padding(
                    padding: EdgeInsets.all(AppSizes.defaultSpace),
                    child: ListView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        /// Search Bar
                        SizedBox(height: AppSizes.spaceBtwItems),
                        AppSearchBar(
                          text: 'Search in ECom',
                          showBorder: true,
                          showBackground: false,
                          padding: EdgeInsets.zero,
                          icon: Icons.search,
                        ),
                        const SizedBox(height: AppSizes.spaceBtwItems),

                        /// Featured Brands
                        AppSectionHeading(
                          title: 'Featured Brands',
                          onPressed: () => Get.to(() => const AllBrandsScreen()),
                        ),
                        const SizedBox(height: AppSizes.spaceBtwItems / 1.5),

                        /// Grid Layout of Brands
                        AppGridlayout(
                          itemCount: 4,
                          mainAxisExtent: 70,
                          itemBuilder: (_, index) {
                            return BrandCard(showBorder: true, onTap: () => Get.to(() => const BrandProductsScreen()));
                          },
                        ),
                      ],
                    ),
                  ),

                  /// Categories Tabs
                  bottom: AppTabBar(
                    tabs: categories.map((category) => Tab(child: Text(category.name))).toList(),
                  ),
                ),
              ];
            },
            body: TabBarView(
              children: categories.map((category) => const CategoryTab()).toList(),
            ),
          ),
        ),
      );
    });
  }
}
