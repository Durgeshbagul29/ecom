import 'package:ecom/bindings/general_bindings.dart';
import 'package:ecom/common/widgets/system_ui/app_system_ui_overlay.dart';
import 'package:ecom/data/repositories/AuthenticationRepository/authentication_repository.dart';
import 'package:ecom/routes/app_routes.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/helpers/helper_functions.dart';
import 'package:ecom/utils/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

final RouteObserver<ModalRoute<void>> routeObserver = RouteObserver<ModalRoute<void>>();

class EComApp extends StatelessWidget {
  const EComApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'ECom',
      debugShowCheckedModeBanner: false,
      navigatorObservers: [routeObserver],
      /// theme changing depends on system
      themeMode: ThemeMode.system,
      // set light theme
      theme: AppTheme.lightTheme,
      // set dark theme
      darkTheme: AppTheme.darkTheme,
      // Keep Android/iOS system bars synchronized with active light/dark theme across all routes.
      builder: (context, child) {
        return AppSystemUiOverlay(
          child: child ?? const SizedBox.shrink(),
        );
      },
      // when app running then load
      initialBinding: GeneralBindings(),
      getPages: AppRoutes.pages,
      onReady: () {
        if (Get.isRegistered<AuthenticationRepository>()) {
          AuthenticationRepository.instance.handleInitialRedirect();
        }
      },
      // Show loader or circular progress indicator meanwhile authentication repository is deciding to show relevant screen.
      home: Builder(
        builder: (context) {
          final isDark = AppHelperFunctions.isDarkMode(context);
          return Scaffold(
            backgroundColor: isDark ? AppColors.charcoalBlack : AppColors.white,
            body: const SafeArea(
              child: Center(
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
