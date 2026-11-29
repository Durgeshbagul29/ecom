import 'package:ecom/data/repositories/AuthenticationRepository/authentication_repository.dart';
import 'package:ecom/features/personalization/controllers/user_controller.dart';
import 'package:ecom/features/personalization/screens/account/account_screen.dart';
import 'package:ecom/features/shop/controllers/home_controller.dart';
import 'package:ecom/features/shop/screens/home/home_screen.dart';
import 'package:ecom/features/shop/screens/store/store_screen.dart';
import 'package:ecom/features/shop/screens/wishlist/wishlist_screen.dart';
import 'package:ecom/routes/app_routes.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:ecom/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Controller for managing navigation state across bottom-navigation tabs.
class NavigationController extends GetxController {
  static NavigationController get instance =>
      Get.isRegistered<NavigationController>()
          ? Get.find<NavigationController>()
          : Get.put<NavigationController>(NavigationController());

  static const int tabCount = 4;

  final RxInt selectedIndex = 0.obs;

  void changeIndex(int index) {
    if (index < 0 || index >= tabCount) return;
    selectedIndex.value = index;
  }

  void resetIndex() {
    selectedIndex.value = 0;
  }
}

class NavigationMenu extends StatelessWidget {
  const NavigationMenu({super.key});

  static const List<Widget> _screens = <Widget>[
    HomeScreen(),
    StoreScreen(),
    WishlistScreen(),
    AccountScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = AppHelperFunctions.isDarkMode(context);

    final NavigationController controller = NavigationController.instance;
    final UserController userController = UserController.instance;
    HomeController.instance;

    return Scaffold(
      backgroundColor: isDark ? AppColors.charcoalBlack : AppColors.white,
      body: Column(
        children: [
          Expanded(
            child: Obx(() {
              final safeIndex = controller.selectedIndex.value
                  .clamp(0, _screens.length - 1);
              return IndexedStack(
                index: safeIndex,
                children: _screens,
              );
            }),
          ),
          Obx(() {
            final isLoading = userController.profileLoading.value;
            final error = userController.profileError.value;
            final isMissing = userController.isProfileMissing.value;
            final isExpired = userController.isSessionExpired.value;

            if (!isLoading && error != null && error.isNotEmpty) {
              return _ProfileStatusBanner(
                isDark: isDark,
                icon: Icons.error_outline_rounded,
                accentColor: AppColors.error,
                message: error,
                actionLabel: isExpired ? 'Sign In' : 'Retry',
                onAction: () {
                  if (isExpired) {
                    if (Get.isRegistered<AuthenticationRepository>()) {
                      AuthenticationRepository.instance.logout();
                    } else {
                      Get.offAllNamed(AppRoutes.login);
                    }
                  } else {
                    userController.retryFetchUserRecord();
                  }
                },
              );
            }

            if (!isLoading && isMissing) {
              return _ProfileStatusBanner(
                isDark: isDark,
                icon: Icons.person_outline_rounded,
                accentColor: AppColors.primary,
                message: 'Your profile is not saved in Firestore yet.',
                actionLabel: 'Setup Profile',
                onAction: userController.createMissingUserProfile,
              );
            }

            return const SizedBox.shrink();
          }),
        ],
      ),
      bottomNavigationBar: Obx(
        () => BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: isDark ? AppColors.charcoalBlack : AppColors.white,
          elevation: 8,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: isDark ? AppColors.grey : AppColors.darkGrey,
          selectedLabelStyle: const TextStyle(
            fontSize: AppSizes.fontSizeXs,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: const TextStyle(fontSize: 12),
          currentIndex:
              controller.selectedIndex.value.clamp(0, _screens.length - 1),
          onTap: controller.changeIndex,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
            BottomNavigationBarItem(
                icon: Icon(Icons.shopping_bag), label: "Store"),
            BottomNavigationBarItem(
                icon: Icon(Icons.favorite), label: "Wishlist"),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
          ],
        ),
      ),
    );
  }
}

class _ProfileStatusBanner extends StatelessWidget {
  const _ProfileStatusBanner({
    required this.isDark,
    required this.icon,
    required this.accentColor,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final bool isDark;
  final IconData icon;
  final Color accentColor;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.md,
        vertical: AppSizes.sm,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardBlack : AppColors.lightGrey,
        border: Border(
          top: BorderSide(
            color: accentColor.withValues(alpha: 0.35),
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: accentColor, size: AppSizes.iconMd),
          const SizedBox(width: AppSizes.sm),
          Expanded(
            child: Text(
              message,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isDark ? AppColors.white : AppColors.textPrimary,
                  ),
            ),
          ),
          const SizedBox(width: AppSizes.sm),
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: accentColor,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.sm,
                vertical: AppSizes.xs,
              ),
            ),
            child: Text(
              actionLabel,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
