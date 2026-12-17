import 'package:ecom/bindings/navigation_binding.dart';
import 'package:ecom/features/authentication/screens/login/login_screen.dart';
import 'package:ecom/features/authentication/screens/onboarding/onboarding.dart';
import 'package:ecom/features/authentication/screens/signup/signup_screen.dart';
import 'package:ecom/features/authentication/screens/signup/verify_email_screen.dart';
import 'package:ecom/features/personalization/screens/account/account_screen.dart';
import 'package:ecom/features/personalization/screens/profile/profile_screen.dart';
import 'package:ecom/features/shop/screens/all_products/all_products.dart';
import 'package:ecom/features/shop/screens/cart/cart_screen.dart';
import 'package:ecom/features/shop/screens/home/home_screen.dart';
import 'package:ecom/features/shop/screens/store/store_screen.dart';
import 'package:ecom/features/shop/screens/wishlist/wishlist_screen.dart';
import 'package:ecom/navigation_menu.dart';
import 'package:get/get.dart';

/// Centralized GetX named routes so route transitions stay opaque and bindings
/// are initialized deterministically on startup, navigation, and Hot Restart.
class AppRoutes {
  AppRoutes._();

  static const String navigationMenu = '/NavigationMenu';
  static const String home = '/HomeScreen';
  static const String store = '/StoreScreen';
  static const String allProducts = '/AllProductsScreen';
  static const String cart = '/CartScreen';
  static const String wishlist = '/WishlistScreen';
  static const String account = '/AccountScreen';
  static const String profile = '/ProfileScreen';
  static const String login = '/LoginScreen';
  static const String signup = '/SignUpScreen';
  static const String onboarding = '/OnBoardingScreen';
  static const String verifyEmail = '/VerifyEmailScreen';
  static const String noInternet = '/NoInternetScreen';

  static final List<GetPage<dynamic>> pages = <GetPage<dynamic>>[
    GetPage<dynamic>(
      name: navigationMenu,
      page: () => const NavigationMenu(),
      binding: NavigationBinding(),
      opaque: true,
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 200),
    ),
    GetPage<dynamic>(
      name: home,
      page: () => const HomeScreen(),
      opaque: true,
    ),
    GetPage<dynamic>(
      name: store,
      page: () => const StoreScreen(),
      opaque: true,
    ),
    GetPage<dynamic>(
      name: allProducts,
      page: () => const AllProductsScreen(title: 'All Products'),
      opaque: true,
    ),
    GetPage<dynamic>(
      name: cart,
      page: () => const CartScreen(),
      opaque: true,
    ),
    GetPage<dynamic>(
      name: wishlist,
      page: () => const WishlistScreen(),
      opaque: true,
    ),
    GetPage<dynamic>(
      name: account,
      page: () => const AccountScreen(),
      opaque: true,
    ),
    GetPage<dynamic>(
      name: profile,
      page: () => const ProfileScreen(),
      opaque: true,
    ),
    GetPage<dynamic>(
      name: login,
      page: () => const LoginScreen(),
      opaque: true,
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 200),
    ),
    GetPage<dynamic>(
      name: signup,
      page: () => const SignUpScreen(),
      opaque: true,
    ),
    GetPage<dynamic>(
      name: onboarding,
      page: () => const OnBoardingScreen(),
      opaque: true,
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 200),
    ),
    GetPage<dynamic>(
      name: verifyEmail,
      page: () => VerifyEmailScreen(
        email: Get.arguments is String ? Get.arguments as String : null,
      ),
      opaque: true,
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 200),
    ),
  ];

  static const Map<String, String> _routeAliases = <String, String>{
    '/home': home,
    '/store': store,
    '/all-products': allProducts,
    '/cart': cart,
    '/wishlist': wishlist,
    '/account': account,
    '/profile': profile,
  };

  /// Navigates to [targetScreen] if it matches a registered route or alias.
  static void openTargetScreen(String targetScreen) {
    final trimmed = targetScreen.trim();
    if (trimmed.isEmpty) return;

    final resolved = _routeAliases[trimmed.toLowerCase()] ?? trimmed;
    final isRegistered = pages.any((page) => page.name == resolved);
    if (!isRegistered) return;

    Get.toNamed(resolved);
  }
}
