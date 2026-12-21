import 'package:ecom/data/repositories/address/address_repository.dart';
import 'package:ecom/features/personalization/models/address_model.dart';
import 'package:ecom/utils/constants/images.dart';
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
  final Rx<AddressModel> selectedAddress = AddressModel.empty().obs;
  final addressRepository = Get.put(AddressRepository());

  /// Fetch all user specific addresses
  Future<List<AddressModel>> getAllUserAddresses() async {
    try {
      final addresses = await addressRepository.fetchUserAddresses();
      selectedAddress.value = addresses.firstWhere(
        (element) => element.selectedAddress,
        orElse: () => AddressModel.empty(),
      );
      return addresses;
    } catch (e) {
      AppLoaders.errorSnackBar(
        title: 'Address not found',
        message: e.toString(),
      );
      return [];
    }
  }

  /// Select a new address and persist the selection in Firestore.
  Future<void> selectAddress(AddressModel newSelectedAddress) async {
    try {
      final previousAddress = selectedAddress.value;
      if (previousAddress.id == newSelectedAddress.id) return;

      // Clear the previously selected field
      if (previousAddress.id.isNotEmpty) {
        await addressRepository.updateSelectedField(previousAddress.id, false);
        previousAddress.selectedAddress = false;
      }

      // Assign selected address
      newSelectedAddress.selectedAddress = true;
      selectedAddress.value = newSelectedAddress;

      // Set the "SelectedAddress" field to true for the newly selected address
      await addressRepository.updateSelectedField(
        newSelectedAddress.id,
        true,
      );
    } catch (e) {
      AppLoaders.errorSnackBar(
        title: 'Error in Selection',
        message: e.toString(),
      );
    }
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
