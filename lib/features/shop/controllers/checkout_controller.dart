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
  final RxString loadingPaymentId = ''.obs;

  bool get isProcessingSelection => loadingPaymentId.value.isNotEmpty;

  final List<PaymentMethodModel> paymentMethods = const [
    PaymentMethodModel(
      id: 'phonepe',
      name: 'PhonePe',
      subtitle: 'UPI',
      image: AppImages.phonePay,
    ),
    PaymentMethodModel(
      id: 'gpay',
      name: 'Google Pay',
      subtitle: 'UPI',
      image: AppImages.googlePay,
    ),
    PaymentMethodModel(
      id: 'other_upi',
      name: 'Other UPI ID',
      subtitle: 'BHIM, Paytm UPI & more',
      icon: Iconsax.scan_barcode,
      iconColor: Color(0xFF00A86B),
    ),
    PaymentMethodModel(
      id: 'visa',
      name: 'Visa',
      subtitle: 'Credit / Debit Card',
      image: AppImages.visa,
    ),
    PaymentMethodModel(
      id: 'card',
      name: 'Credit / Debit Card',
      subtitle: 'Mastercard, RuPay & more',
      icon: Iconsax.card,
      iconColor: AppColors.primary,
    ),
    PaymentMethodModel(
      id: 'netbanking',
      name: 'Net Banking',
      subtitle: 'All major banks',
      icon: Iconsax.bank,
      iconColor: AppColors.secondary,
    ),
    PaymentMethodModel(
      id: 'wallets',
      name: 'Wallets',
      subtitle: 'Paytm, Amazon Pay & more',
      icon: Iconsax.wallet_2,
      iconColor: AppColors.warning,
    ),
    PaymentMethodModel(
      id: 'cod',
      name: 'Cash on Delivery',
      subtitle: 'Pay on delivery',
      icon: Iconsax.money_recive,
      iconColor: AppColors.success,
    ),
  ];

  @override
  void onInit() {
    selectedPaymentMethod.value = paymentMethods.first;
    super.onInit();
  }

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

  Future<void> selectPaymentMethod(BuildContext context) {
    loadingPaymentId.value = '';

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        final maxHeight = MediaQuery.of(sheetContext).size.height * 0.9;

        return Obx(
          () => PopScope(
            canPop: !isProcessingSelection,
            child: SafeArea(
              top: false,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxHeight),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSizes.defaultSpace,
                        0,
                        AppSizes.sm + 4,
                        0,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Select Payment Method',
                              style: Theme.of(sheetContext)
                                  .textTheme
                                  .titleLarge,
                            ),
                          ),
                          IconButton(
                            onPressed: isProcessingSelection
                                ? null
                                : () => Navigator.of(sheetContext).pop(),
                            icon: const Icon(Icons.close),
                            tooltip: 'Close',
                          ),
                        ],
                      ),
                    ),
                    Flexible(
                      child: ListView.builder(
                        shrinkWrap: true,
                        padding: const EdgeInsets.fromLTRB(
                          AppSizes.sm + 4,
                          AppSizes.xs,
                          AppSizes.sm + 4,
                          AppSizes.md,
                        ),
                        itemCount: paymentMethods.length,
                        itemBuilder: (_, index) => PaymentTile(
                          paymentMethod: paymentMethods[index],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
