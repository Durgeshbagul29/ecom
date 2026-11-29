import 'package:ecom/data/repositories/user/user_repository.dart';
import 'package:ecom/features/personalization/controllers/user_controller.dart';
import 'package:ecom/features/shop/controllers/home_controller.dart';
import 'package:ecom/navigation_menu.dart';
import 'package:get/get.dart';

/// Registers all controllers and repositories required by [NavigationMenu]
/// and its child tabs before any UI widget builds.
class NavigationBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<UserRepository>()) {
      Get.put<UserRepository>(UserRepository(), permanent: true);
    }
    if (!Get.isRegistered<UserController>()) {
      Get.put<UserController>(UserController(), permanent: true);
    }
    if (!Get.isRegistered<NavigationController>()) {
      Get.put<NavigationController>(NavigationController());
    }
    if (!Get.isRegistered<HomeController>()) {
      Get.put<HomeController>(HomeController());
    }

    // Trigger non-blocking profile fetch once dependencies are ready.
    UserController.instance.ensureUserLoaded();
  }
}
