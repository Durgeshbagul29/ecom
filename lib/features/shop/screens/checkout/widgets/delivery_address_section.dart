import 'package:ecom/common/widgets/shimmers/shimmer.dart';
import 'package:ecom/common/widgets/texts/app_section_heading.dart';
import 'package:ecom/features/personalization/controllers/address_controller.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DeliveryAddressSection extends StatelessWidget {
  const DeliveryAddressSection({super.key});

  @override
  Widget build(BuildContext context) {
    final addressController = Get.put(AddressController());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeading(
          title: 'Delivery Address',
          buttonTitle: 'Change',
          onPressed: () => addressController.selectNewAddressPopup(context),
        ),
        Obx(() {
          final selected = addressController.selectedAddress.value;
          final isLoading = addressController.isLoadingAddresses.value;

          if (isLoading && selected.id.isEmpty) {
            return const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppShimmerEffect(width: 140, height: 16, radius: AppSizes.xs),
                SizedBox(height: AppSizes.spaceBtwItems / 2),
                AppShimmerEffect(width: 120, height: 14, radius: AppSizes.xs),
                SizedBox(height: AppSizes.spaceBtwItems / 2),
                AppShimmerEffect(
                  width: double.infinity,
                  height: 14,
                  radius: AppSizes.xs,
                ),
              ],
            );
          }

          if (selected.id.isEmpty) {
            return Text(
              'Select Address',
              style: Theme.of(context).textTheme.bodyMedium,
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                selected.name,
                style: Theme.of(context).textTheme.bodyLarge,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSizes.spaceBtwItems / 2),
              Row(
                children: [
                  const Icon(Icons.phone, color: AppColors.darkGrey, size: 16),
                  const SizedBox(width: AppSizes.spaceBtwItems),
                  Expanded(
                    child: Text(
                      selected.formattedPhoneNo,
                      style: Theme.of(context).textTheme.bodyMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.spaceBtwItems / 2),
              Row(
                children: [
                  const Icon(
                    Icons.location_history,
                    color: AppColors.darkGrey,
                    size: 16,
                  ),
                  const SizedBox(width: AppSizes.spaceBtwItems),
                  Expanded(
                    child: Text(
                      selected.toString(),
                      style: Theme.of(context).textTheme.bodyMedium,
                      softWrap: true,
                    ),
                  ),
                ],
              ),
            ],
          );
        }),
      ],
    );
  }
}
