import 'package:ecom/data/repositories/user/user_repository.dart';
import 'package:ecom/utils/helpers/network_manager.dart';
import 'package:get/get.dart';

/// Registers app-wide persistent services before any route or controller runs.
class GeneralBindings extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<NetworkManager>()) {
      Get.put<NetworkManager>(NetworkManager(), permanent: true);
    }
    if (!Get.isRegistered<UserRepository>()) {
      Get.put<UserRepository>(UserRepository(), permanent: true);
    }
  }
}
