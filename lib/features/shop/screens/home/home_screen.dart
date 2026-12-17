import 'package:ecom/common/custom_shapes/containers/app_header_container.dart';
import 'package:ecom/common/widgets/layouts/grid_layout.dart';
import 'package:ecom/common/widgets/products_cart/vertical_product_card.dart';
import 'package:ecom/common/widgets/shimmers/vertical_product_shimmer.dart';
import 'package:ecom/common/widgets/system_ui/app_system_ui_overlay.dart';
import 'package:ecom/common/widgets/texts/app_section_heading.dart';
import 'package:ecom/features/shop/controllers/product/product_controller.dart';
import 'package:ecom/features/shop/screens/all_products/all_products.dart';
import 'package:ecom/features/shop/screens/home/widgets/banner_slider.dart';
import 'package:ecom/features/shop/screens/home/widgets/home_appbar.dart';
import 'package:ecom/features/shop/screens/home/widgets/home_categories.dart';
import 'package:ecom/features/shop/screens/home/widgets/app_search_bar.dart';
import 'package:ecom/utils/constants/app_text.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final homeController = Get.put(ProductController());

    return AppSystemUiOverlay(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      child: Scaffold(
        body: Column(
          children: [
            /// Top Safe Area with Primary Color (stays pinned on scroll)
            Container(
              width: double.infinity,
              color: AppColors.primary,
              child: const SafeArea(
                bottom: false,
                left: false,
                right: false,
                child: SizedBox.shrink(),
              ),
            ),

            /// Scrollable Home Content
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      /// Header
                      AppHeaderContainer(
                        child: Column(
                          children: [
                            /// App Bar
                            const HomeAppBar(),
                            const SizedBox(height: AppSizes.spaceBtwSections),

                            /// Search Bar
                            AppSearchBar(
                              text: AppText.searchBarTitle,
                              icon: Icons.search,
                            ),

                            /// Categories
                            const Padding(
                              padding: EdgeInsets.only(
                                left: AppSizes.defaultSpace,
                                top: AppSizes.defaultSpace,
                              ),
                              child: Column(
                                children: [
                                  // category Heading
                                  AppSectionHeading(
                                    title: AppText.popularCategories,
                                    showActionButton: false,
                                    textColor: AppColors.white,
                                  ),
                                  SizedBox(height: AppSizes.spaceBtwItems),

                                  // Categories List
                                  HomeCategories(),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSizes.spaceBtwSections),
                          ],
                        ),
                      ),

                      /// ------ Home Body ------
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.defaultSpace,
                        ),
                        child: Column(
                          children: [
                            /// Home Banners Slider
                            const BannerSlider(
                              cHeight: AppSizes.bannerHeight,
                              autoPlay: true,
                              autoPlaySec: AppSizes.bannerAutoPlayIntervalSec,
                            ),
                            const SizedBox(height: AppSizes.spaceBtwSections),

                            /// Popular Products Heading
                            AppSectionHeading(
                              title: 'Popular Products',
                              onPressed: () => Get.to(
                                () => AllProductsScreen(
                                  title: 'Popular Products',
                                  // query: FirebaseFirestore.instance
                                  //     .collection('Products')
                                  //     .where('IsFeatures', isEqualTo: true)
                                  //     .limit(6),
                                  futureMethod: homeController
                                      .fetchAllFeaturedProducts(),
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSizes.spaceBtwItems),

                            /// Home Popular Products with Grid Layout
                            Obx(() {
                              if (homeController.isLoading.value) {
                                return const AppVerticalProductShimmer();
                              }

                              if (homeController.featuredProducts.isEmpty) {
                                return Center(
                                  child: Text(
                                    'No Data Found!',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium,
                                  ),
                                );
                              }

                              return AppGridlayout(
                                itemCount:
                                    homeController.featuredProducts.length,
                                itemBuilder: (_, index) => VerticalProductCard(
                                  product:
                                      homeController.featuredProducts[index],
                                ),
                              );
                            }),

                            const SizedBox(height: AppSizes.spaceBtwSections),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
