import 'package:ecom/common/widgets/texts/app_section_heading.dart';
import 'package:ecom/features/shop/models/payment_method_model.dart';
import 'package:ecom/features/shop/screens/checkout/widgets/payment_tile.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/images.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class CheckoutController extends GetxController {
  static CheckoutController get instance => Get.find();

  final Rx<PaymentMethodModel> selectedPaymentMethod =
      PaymentMethodModel.empty().obs;

  /// Holds the `id` of the payment method currently being applied.
  final RxString loadingPaymentId = ''.obs;

  bool get isProcessingSelection => loadingPaymentId.value.isNotEmpty;

  /// All supported payment methods (PNG logos where available, vector icons otherwise).
  final List<PaymentMethodModel> paymentMethods = const [
    // UPI
    PaymentMethodModel(
      id: 'phonepe',
      name: 'PhonePe',
      subtitle: 'UPI · Instant payment',
      category: 'UPI',
      image: AppImages.phonePay,
    ),
    PaymentMethodModel(
      id: 'gpay',
      name: 'Google Pay',
      subtitle: 'UPI · Instant payment',
      category: 'UPI',
      image: AppImages.googlePay,
    ),
    PaymentMethodModel(
      id: 'other_upi',
      name: 'Other UPI ID',
      subtitle: 'BHIM, Paytm UPI & more',
      category: 'UPI',
      icon: Iconsax.scan_barcode,
      iconColor: Color(0xFF00A86B),
    ),

    // Cards
    PaymentMethodModel(
      id: 'visa',
      name: 'Visa',
      subtitle: 'Credit / Debit Card',
      category: 'Cards',
      image: AppImages.visa,
    ),
    PaymentMethodModel(
      id: 'card',
      name: 'Credit / Debit Card',
      subtitle: 'Mastercard, RuPay & more',
      category: 'Cards',
      icon: Iconsax.card,
      iconColor: AppColors.primary,
    ),

    // More Options
    PaymentMethodModel(
      id: 'netbanking',
      name: 'Net Banking',
      subtitle: 'All major Indian banks',
      category: 'More Options',
      icon: Iconsax.bank,
      iconColor: AppColors.secondary,
    ),
    PaymentMethodModel(
      id: 'wallets',
      name: 'Wallets',
      subtitle: 'Paytm, Amazon Pay & more',
      category: 'More Options',
      icon: Iconsax.wallet_2,
      iconColor: AppColors.warning,
    ),
    PaymentMethodModel(
      id: 'cod',
      name: 'Cash on Delivery',
      subtitle: 'Pay when your order arrives',
      category: 'More Options',
      icon: Iconsax.money_recive,
      iconColor: AppColors.success,
    ),
  ];

  Map<String, List<PaymentMethodModel>> get groupedPaymentMethods {
    final grouped = <String, List<PaymentMethodModel>>{};
    for (final method in paymentMethods) {
      grouped.putIfAbsent(method.category, () => []).add(method);
    }
    return grouped;
  }

  @override
  void onInit() {
    selectedPaymentMethod.value = paymentMethods.first;
    super.onInit();
  }

  /// Selects a payment method with a brief loading indicator and closes the sheet.
  Future<void> choosePaymentMethod(
    BuildContext sheetContext,
    PaymentMethodModel paymentMethod,
  ) async {
    if (isProcessingSelection) return;

    if (selectedPaymentMethod.value.id == paymentMethod.id) {
      if (sheetContext.mounted) Navigator.of(sheetContext).pop();
      return;
    }

    loadingPaymentId.value = paymentMethod.id;
    try {
      await Future<void>.delayed(const Duration(milliseconds: 600));
      selectedPaymentMethod.value = paymentMethod;
      if (sheetContext.mounted) Navigator.of(sheetContext).pop();
    } finally {
      loadingPaymentId.value = '';
    }
  }

  /// Opens the payment method selection modal bottom sheet.
  Future<void> selectPaymentMethod(BuildContext context) {
    loadingPaymentId.value = '';
    final grouped = groupedPaymentMethods;

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        final maxHeight = MediaQuery.of(sheetContext).size.height * 0.82;

        return Obx(
          () => PopScope(
            canPop: !isProcessingSelection,
            child: SafeArea(
              top: false,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxHeight),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.lg,
                    0,
                    AppSizes.lg,
                    AppSizes.lg,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AppSectionHeading(
                        title: 'Select Payment Method',
                        showActionButton: false,
                      ),
                      const SizedBox(height: AppSizes.xs),
                      Text(
                        'Choose how you would like to pay for your order',
                        style: Theme.of(sheetContext)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: AppColors.darkGrey),
                      ),
                      const SizedBox(height: AppSizes.spaceBtwItems),
                      const Divider(height: 1),
                      const SizedBox(height: AppSizes.spaceBtwItems),
                      Flexible(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (final entry in grouped.entries) ...[
                                Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSizes.sm,
                                  ),
                                  child: Text(
                                    entry.key.toUpperCase(),
                                    style: Theme.of(sheetContext)
                                        .textTheme
                                        .labelMedium
                                        ?.copyWith(
                                          color: AppColors.darkGrey,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.8,
                                        ),
                                  ),
                                ),
                                for (final method in entry.value) ...[
                                  PaymentTile(paymentMethod: method),
                                  const SizedBox(
                                    height: AppSizes.spaceBtwItems / 2,
                                  ),
                                ],
                                const SizedBox(
                                  height: AppSizes.spaceBtwItems / 2,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
