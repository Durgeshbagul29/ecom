import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecom/common/widgets/appbar/appbar.dart';
import 'package:ecom/common/widgets/loaders/animation_loader.dart';
import 'package:ecom/common/widgets/products_cart/sortable_products.dart';
import 'package:ecom/common/widgets/shimmers/vertical_product_shimmer.dart';
import 'package:ecom/features/shop/controllers/product/all_product_controller.dart';
import 'package:ecom/features/shop/models/product_model.dart';
import 'package:ecom/utils/constants/images.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:ecom/utils/helpers/cloud_helpers.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AllProductsScreen extends StatelessWidget {
  const AllProductsScreen({
    super.key,
    required this.title,
    this.query,
    this.futureMethod,
  });

  final String title;
  final Query? query;
  final Future<List<ProductModel>>? futureMethod;

  @override
  Widget build(BuildContext context) {
    // Initialize controller for managing product fetching
    final controller = Get.put(AllProductController());

    return Scaffold(
      appBar: CustomAppBar(title: Text(title), showBackArrow: true),
      body: SafeArea(
        top: false,
        child: FutureBuilder(
          future: futureMethod ?? controller.fetchProductsByQuery(query),
          builder: (context, snapshot) {
            /// Check the state of the FutureBuilder snapshot
            const loader = SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(AppSizes.defaultSpace),
                child: AppVerticalProductShimmer(),
              ),
            );

            const emptyWidget = Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(AppSizes.defaultSpace),
                child: AnimationLoaderWidget(
                  text: 'No Products Found!..',
                  animation: AppImages.emptyBoxAnimation,
                ),
              ),
            );

            final widget = AppCloudHelperFunction.checkMultiRecordState(
              snapshot: snapshot,
              loader: loader,
              nothingFound: emptyWidget,
              error: const Center(child: Text('Something went wrong..')),
            );

            // Return appropriate widget based on snapshot state
            if (widget != null) return widget;

            // Products found
            final products = snapshot.data!;

            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.defaultSpace),
                child: SortableProducts(products: products),
              ),
            );
          },
        ),
      ),
    );
  }
}
