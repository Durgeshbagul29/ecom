import 'package:ecom/common/custom_shapes/containers/circular_container.dart';
import 'package:ecom/common/widgets/chips/choice_chip.dart';
import 'package:ecom/common/widgets/texts/app_section_heading.dart';
import 'package:ecom/common/widgets/texts/product_price_text.dart';
import 'package:ecom/common/widgets/texts/product_title_text.dart';
import 'package:ecom/features/shop/controllers/product/product_controller.dart';
import 'package:ecom/features/shop/controllers/product/variation_controller.dart';
import 'package:ecom/features/shop/models/product_model.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:ecom/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProductAttributes extends StatelessWidget {
  const ProductAttributes({super.key, required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final isDark = AppHelperFunctions.isDarkMode(context);
    final controller = Get.isRegistered<VariationController>()
        ? VariationController.instance
        : Get.put(VariationController());
    final productController = Get.isRegistered<ProductController>()
        ? ProductController.instance
        : Get.put(ProductController());

    final attributes = product.productAttributes ?? [];
    final variations = product.productVariations ?? [];

    return Obx(
      () => Column(
        children: [
          /// Selected Attributes Pricing and Description
          if (controller.selectedVariation.value.id.isNotEmpty) ...[
            CircularContainer(
              padding: const EdgeInsets.all(AppSizes.md),
              backgroundColor: isDark ? AppColors.darkerGrey : AppColors.grey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Title, Price and Stock Status
                  Row(
                    children: [
                      const AppSectionHeading(
                        title: 'Variation',
                        showActionButton: false,
                      ),
                      const SizedBox(width: AppSizes.spaceBtwItems),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const ProductTitleText(
                                  title: 'Price:',
                                  smallSize: true,
                                ),
                                const SizedBox(width: AppSizes.spaceBtwItems),

                                /// Actual Price (if discounted)
                                if (controller
                                            .selectedVariation
                                            .value
                                            .salePrice >
                                        0 &&
                                    controller
                                            .selectedVariation
                                            .value
                                            .salePrice <
                                        controller
                                            .selectedVariation
                                            .value
                                            .price) ...[
                                  ProductPriceText(
                                    price: productController.formatPrice(
                                      controller.selectedVariation.value.price,
                                    ),
                                    lineThrough: true,
                                  ),
                                  const SizedBox(width: AppSizes.spaceBtwItems),
                                ],

                                /// Active / Sale Price
                                ProductPriceText(
                                  price: controller.getVariationPrice(),
                                ),
                              ],
                            ),

                            /// Stock
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const ProductTitleText(
                                  title: 'Stock:',
                                  smallSize: true,
                                ),
                                const SizedBox(width: AppSizes.spaceBtwItems),
                                Text(
                                  controller.variationStockStatus.value,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  /// Variation Description
                  if (controller.selectedVariation.value.description != null &&
                      controller
                          .selectedVariation
                          .value
                          .description!
                          .isNotEmpty) ...[
                    const SizedBox(height: AppSizes.spaceBtwItems / 2),
                    ProductTitleText(
                      title: controller.selectedVariation.value.description!,
                      smallSize: true,
                      maxLines: 4,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSizes.spaceBtwItems),
          ],

          /// Attributes
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: attributes.map((attribute) {
              final attributeName = attribute.name ?? '';
              final attributeValues = attribute.values ?? [];
              final availableValues = controller
                  .getAttributesAvailabilityInVariation(
                    variations,
                    attributeName,
                  );

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppSectionHeading(
                    title: attributeName,
                    showActionButton: false,
                  ),
                  const SizedBox(height: AppSizes.spaceBtwItems / 2),
                  Wrap(
                    spacing: 8,
                    children: attributeValues.map((attributeValue) {
                      final isSelected =
                          controller.selectedAttributes[attributeName] ==
                          attributeValue;
                      final available = availableValues.contains(
                        attributeValue,
                      );

                      return AppChoiceChip(
                        text: attributeValue,
                        selected: isSelected,
                        onSelected: available
                            ? (selected) {
                                if (selected) {
                                  controller.onAttributeSelected(
                                    product,
                                    attributeName,
                                    attributeValue,
                                  );
                                }
                              }
                            : null,
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSizes.spaceBtwItems / 2),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
