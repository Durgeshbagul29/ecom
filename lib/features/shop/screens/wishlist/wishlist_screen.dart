import 'package:ecom/common/widgets/appbar/appbar.dart';
import 'package:ecom/common/widgets/layouts/grid_layout.dart';
import 'package:ecom/common/widgets/loaders/animation_loader.dart';
import 'package:ecom/common/widgets/products_cart/vertical_product_card.dart';
import 'package:ecom/common/widgets/shimmers/vertical_product_shimmer.dart';
import 'package:ecom/features/shop/controllers/product/favourites_controller.dart';
import 'package:ecom/navigation_menu.dart';
import 'package:ecom/routes/app_routes.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/images.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  late final FavouritesController _controller;

  @override
  void initState() {
    super.initState();
    _controller = FavouritesController.instance;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_controller.syncUserScope()) {
        _controller.fetchFavouriteProducts();
      }
    });
  }

  void _goToHome(BuildContext context) {
    final navigator = Navigator.of(context);
    if (Get.isRegistered<NavigationController>()) {
      NavigationController.instance.changeIndex(0);
      if (navigator.canPop()) {
        navigator.popUntil((route) => route.isFirst);
      }
    } else {
      Get.offAllNamed(AppRoutes.navigationMenu);
    }
  }

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();

    return Scaffold(
      appBar: CustomAppBar(
        showBackArrow: canPop,
        title: Text(
          'Wishlist',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: () => _controller.fetchFavouriteProducts(showLoader: false),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.defaultSpace),
              child: Obx(() {
                /// Loading State
                if (_controller.isLoading.value &&
                    _controller.favouriteProducts.isEmpty) {
                  return const AppVerticalProductShimmer(itemCount: 6);
                }

                /// Error State
                final error = _controller.errorMessage.value;
                if (error != null && _controller.favouriteProducts.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSizes.spaceBtwSections * 2,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            size: AppSizes.iconLg * 1.5,
                            color: AppColors.error,
                          ),
                          const SizedBox(height: AppSizes.spaceBtwItems),
                          Text(
                            error,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: AppSizes.spaceBtwItems),
                          SizedBox(
                            width: 160,
                            child: ElevatedButton(
                              onPressed: _controller.fetchFavouriteProducts,
                              child: const Text('Retry'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                /// Empty State
                if (_controller.favourites.isEmpty ||
                    _controller.favouriteProducts.isEmpty) {
                  return AnimationLoaderWidget(
                    text: 'Whoops! Wishlist is Empty...',
                    animation: AppImages.emptyBoxAnimation,
                    showAction: true,
                    actionText: "Let's add some",
                    onActionPressed: () => _goToHome(context),
                  );
                }

                /// Populated Wishlist Grid
                final products = _controller.favouriteProducts;
                return AppGridlayout(
                  itemCount: products.length,
                  itemBuilder: (_, index) =>
                      VerticalProductCard(product: products[index]),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
