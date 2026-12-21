import 'package:ecom/common/custom_shapes/containers/circular_container.dart';
import 'package:ecom/features/personalization/controllers/address_controller.dart';
import 'package:ecom/features/personalization/models/address_model.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:ecom/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class SingleAddress extends StatelessWidget {
  const SingleAddress({
    super.key,
    required this.address,
    required this.onTap,
  });

  final AddressModel address;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final controller = AddressController.instance;
    final isDark = AppHelperFunctions.isDarkMode(context);

    return Obx(() {
      final selectedAddressId = controller.selectedAddress.value.id;
      final selectedAddress = selectedAddressId == address.id;

      return GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: CircularContainer(
          width: double.infinity,
          shadowBorder: true,
          backgroundColor: selectedAddress
              ? Theme.of(context).primaryColor.withValues(alpha: 0.3)
              : Colors.transparent,
          borderColor: selectedAddress
              ? Colors.transparent
              : isDark
                  ? AppColors.darkerGrey
                  : AppColors.grey,
          padding: const EdgeInsets.all(AppSizes.md),
          margin: const EdgeInsets.only(bottom: AppSizes.spaceBtwItems),
          child: Stack(
            children: [
              Positioned(
                right: 5,
                top: 0,
                child: Icon(
                  selectedAddress ? Iconsax.tick_circle5 : null,
                  color: selectedAddress
                      ? isDark
                          ? AppColors.light
                          : AppColors.dark.withValues(alpha: 0.8)
                      : null,
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    address.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSizes.sm / 2),
                  Text(
                    address.formattedPhoneNo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppSizes.sm / 2),
                  Text(address.toString(), softWrap: true),
                  const SizedBox(height: AppSizes.sm / 2),
                ],
              ),
            ],
          ),
        ),
      );
    });
  }
}
