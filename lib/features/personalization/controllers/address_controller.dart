import 'package:ecom/common/widgets/shimmers/address_shimmer.dart';
import 'package:ecom/data/repositories/address/address_repository.dart';
import 'package:ecom/features/personalization/models/address_model.dart';
import 'package:ecom/features/personalization/screens/address/add_new_address_screen.dart';
import 'package:ecom/features/personalization/screens/address/widgets/single_address.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/images.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:ecom/utils/helpers/network_manager.dart';
import 'package:ecom/utils/popups/full_screen_loader.dart';
import 'package:ecom/utils/popups/loaders.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AddressController extends GetxController {
  static AddressController get instance => Get.find();

  // Form text editing controllers
  final name = TextEditingController();
  final phoneNumber = TextEditingController();
  final street = TextEditingController();
  final postalCode = TextEditingController();
  final city = TextEditingController();
  final state = TextEditingController();
  final country = TextEditingController();
  GlobalKey<FormState> addressFormKey = GlobalKey<FormState>();

  RxBool refreshData = true.obs;
  final RxBool isLoadingAddresses = false.obs;
  final RxBool hasLoadedAddresses = false.obs;
  final RxnString addressLoadError = RxnString();
  final RxList<AddressModel> allAddresses = <AddressModel>[].obs;
  final Rx<AddressModel> selectedAddress = AddressModel.empty().obs;
  final RxString loadingAddressId = ''.obs;
  final addressRepository = Get.put(AddressRepository());

  Future<List<AddressModel>>? _activeFetch;

  bool get isProcessingSelection => loadingAddressId.value.isNotEmpty;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!isClosed && !hasLoadedAddresses.value) {
        loadAddresses(showError: false);
      }
    });
  }

  /// Load addresses with reactive loading state (safe outside build phase).
  Future<void> loadAddresses({bool showError = false}) async {
    if (isLoadingAddresses.value) return;
    isLoadingAddresses.value = true;
    try {
      await getAllUserAddresses(showError: showError);
    } finally {
      isLoadingAddresses.value = false;
    }
  }

  /// Fetch all user specific addresses
  Future<List<AddressModel>> getAllUserAddresses({bool showError = true}) {
    if (_activeFetch != null) return _activeFetch!;

    final future = _fetchUserAddresses(showError: showError);
    _activeFetch = future;
    future.whenComplete(() {
      if (identical(_activeFetch, future)) {
        _activeFetch = null;
      }
    });
    return future;
  }

  Future<List<AddressModel>> _fetchUserAddresses({
    required bool showError,
  }) async {
    try {
      final addresses = await addressRepository.fetchUserAddresses();
      allAddresses.assignAll(addresses);
      addressLoadError.value = null;
      selectedAddress.value = addresses.firstWhere(
        (element) => element.selectedAddress,
        orElse: () => AddressModel.empty(),
      );
      return addresses;
    } catch (e) {
      addressLoadError.value = e.toString();
      if (showError) {
        AppLoaders.errorSnackBar(
          title: 'Address not found',
          message: e.toString(),
        );
      }
      return [];
    } finally {
      hasLoadedAddresses.value = true;
    }
  }

  /// Select a new address and persist the selection in Firestore.
  Future<bool> selectAddress(AddressModel newSelectedAddress) async {
    if (isProcessingSelection) return false;

    final previousAddress = selectedAddress.value;
    if (previousAddress.id == newSelectedAddress.id) return true;

    loadingAddressId.value = newSelectedAddress.id;
    try {
      // Set the "SelectedAddress" field to true for the newly selected address
      await addressRepository.updateSelectedField(
        newSelectedAddress.id,
        true,
      );

      // Clear the previously selected field
      if (previousAddress.id.isNotEmpty) {
        await addressRepository.updateSelectedField(previousAddress.id, false);
        previousAddress.selectedAddress = false;
      }

      // Assign selected address
      newSelectedAddress.selectedAddress = true;
      selectedAddress.value = newSelectedAddress;
      allAddresses.refresh();
      return true;
    } catch (e) {
      AppLoaders.errorSnackBar(
        title: 'Error in Selection',
        message: e.toString(),
      );
      return false;
    } finally {
      loadingAddressId.value = '';
    }
  }

  /// Select an address from the checkout bottom sheet and close on success.
  Future<void> chooseDeliveryAddress(
    BuildContext sheetContext,
    AddressModel address,
  ) async {
    final updated = await selectAddress(address);
    if (updated && sheetContext.mounted) {
      Navigator.of(sheetContext).pop();
    }
  }

  /// Show ModalBottomSheet to pick a delivery address or add a new one.
  Future<void> selectNewAddressPopup(BuildContext context) {
    loadingAddressId.value = '';
    if (allAddresses.isEmpty && !isLoadingAddresses.value) {
      loadAddresses(showError: false);
    }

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
                              'Select Address',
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
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.defaultSpace,
                        ),
                        child: _buildAddressSheetBody(sheetContext),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSizes.defaultSpace,
                        AppSizes.sm,
                        AppSizes.defaultSpace,
                        AppSizes.md,
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: isProcessingSelection
                              ? null
                              : () => Get.to(
                                    () => const AddNewAddressScreen(),
                                  ),
                          child: const Text('Add new address'),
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

  Widget _buildAddressSheetBody(BuildContext sheetContext) {
    if (isLoadingAddresses.value && allAddresses.isEmpty) {
      return const SingleChildScrollView(
        padding: EdgeInsets.only(top: AppSizes.sm),
        child: AppAddressShimmer(itemCount: 2),
      );
    }

    if (addressLoadError.value != null && allAddresses.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSizes.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              addressLoadError.value!,
              textAlign: TextAlign.center,
              style: Theme.of(sheetContext).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSizes.sm),
            TextButton(
              onPressed: () => loadAddresses(showError: false),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (allAddresses.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSizes.lg),
        child: Text(
          'No addresses found. Add a delivery address to continue.',
          textAlign: TextAlign.center,
          style: Theme.of(sheetContext)
              .textTheme
              .bodyMedium
              ?.copyWith(color: AppColors.darkGrey),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      padding: const EdgeInsets.only(top: AppSizes.sm),
      itemCount: allAddresses.length,
      itemBuilder: (_, index) {
        final address = allAddresses[index];
        return SingleAddress(
          address: address,
          onTap: () => chooseDeliveryAddress(sheetContext, address),
        );
      },
    );
  }

  /// Validate and save a new address to Firestore.
  Future<void> addNewAddresses() async {
    var loaderOpen = false;
    try {
      // Form validation
      if (addressFormKey.currentState == null ||
          !addressFormKey.currentState!.validate()) {
        return;
      }

      // Dismiss keyboard before opening the full-screen loader
      FocusManager.instance.primaryFocus?.unfocus();

      // Start loading
      FullScreenLoader.openLoadingDialog(
        'Storing Address...',
        AppImages.bubbleLoading,
      );
      loaderOpen = true;

      // Check internet connectivity
      final isConnected = await NetworkManager.instance.isConnected();
      if (!isConnected) {
        FullScreenLoader.stopLoading();
        loaderOpen = false;
        AppLoaders.warningSnackBar(
          title: 'No Internet Connection',
          message: 'Please check your connection and try again.',
        );
        return;
      }

      // Save address data
      final address = AddressModel(
        id: '',
        name: name.text.trim(),
        phoneNumber: phoneNumber.text.trim(),
        street: street.text.trim(),
        city: city.text.trim(),
        state: state.text.trim(),
        postalCode: postalCode.text.trim(),
        country: country.text.trim(),
        selectedAddress: true,
      );

      final id = await addressRepository.addAddress(address);

      // Update selected address status
      address.id = id;
      await selectAddress(address);
      if (!allAddresses.any((item) => item.id == address.id)) {
        allAddresses.add(address);
      }
      addressLoadError.value = null;
      hasLoadedAddresses.value = true;

      // Remove loader
      FullScreenLoader.stopLoading();
      loaderOpen = false;

      // Show success message
      AppLoaders.successSnackBar(
        title: 'Congratulations',
        message: 'Your address has been saved successfully.',
      );

      // Refresh addresses list
      refreshData.toggle();

      // Reset form fields
      resetFormFields();

      // Redirect back
      Get.back();
    } catch (e) {
      if (loaderOpen) {
        FullScreenLoader.stopLoading();
      }
      AppLoaders.errorSnackBar(
        title: 'Address not found',
        message: e.toString(),
      );
    }
  }

  /// Reset all add-address form fields.
  void resetFormFields() {
    name.clear();
    phoneNumber.clear();
    street.clear();
    postalCode.clear();
    city.clear();
    state.clear();
    country.clear();
    addressFormKey.currentState?.reset();
  }

  @override
  void onClose() {
    name.dispose();
    phoneNumber.dispose();
    street.dispose();
    postalCode.dispose();
    city.dispose();
    state.dispose();
    country.dispose();
    super.onClose();
  }
}
