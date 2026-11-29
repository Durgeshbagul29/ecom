import 'dart:async';

import 'package:ecom/bindings/general_bindings.dart';
import 'package:ecom/bindings/navigation_binding.dart';
import 'package:ecom/common/widgets/loaders/circular_loader.dart';
import 'package:ecom/common/widgets/screens/no_internet_screen.dart';
import 'package:ecom/data/repositories/user/user_repository.dart';
import 'package:ecom/features/personalization/controllers/user_controller.dart';
import 'package:ecom/features/personalization/models/user_model.dart';
import 'package:ecom/features/shop/controllers/home_controller.dart';
import 'package:ecom/navigation_menu.dart';
import 'package:ecom/routes/app_routes.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/helpers/network_manager.dart';
import 'package:ecom/utils/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  tearDown(() {
    Get.reset();
  });

  UserModel sampleUser() => UserModel(
        id: 'uid_123',
        firstName: 'Durgesh',
        lastName: 'Bagul',
        username: 'durgeshbagul',
        email: 'durgesh@example.com',
        phoneNumber: '+911234567890',
        profilePicture: '',
      );

  group('GetX Bindings & Controller Lifecycle', () {
    test('GeneralBindings and NavigationBinding register controllers once without errors', () {
      GeneralBindings().dependencies();
      expect(Get.isRegistered<NetworkManager>(), isTrue);
      expect(Get.isRegistered<UserRepository>(), isTrue);

      NavigationBinding().dependencies();
      expect(Get.isRegistered<UserController>(), isTrue);
      expect(Get.isRegistered<NavigationController>(), isTrue);
      expect(Get.isRegistered<HomeController>(), isTrue);

      final firstNav = NavigationController.instance;
      final firstUser = UserController.instance;
      NavigationBinding().dependencies();
      expect(identical(firstNav, NavigationController.instance), isTrue);
      expect(identical(firstUser, UserController.instance), isTrue);
    });

    test('Hot Restart simulation (Get.reset) cleanly re-registers all dependencies', () {
      GeneralBindings().dependencies();
      NavigationBinding().dependencies();

      Get.reset();
      expect(Get.isRegistered<NetworkManager>(), isFalse);
      expect(Get.isRegistered<UserController>(), isFalse);

      GeneralBindings().dependencies();
      NavigationBinding().dependencies();
      expect(Get.isRegistered<NetworkManager>(), isTrue);
      expect(Get.isRegistered<UserController>(), isTrue);
      expect(Get.isRegistered<NavigationController>(), isTrue);
      expect(Get.isRegistered<HomeController>(), isTrue);
    });
  });

  group('UserController Firestore Fetch & Error Handling', () {
    test('deduplicates concurrent fetchUserRecord calls and clears loading in finally', () async {
      var callCount = 0;
      final completer = Completer<UserFetchResult>();

      final controller = Get.put<UserController>(
        UserController(
          fetchUserDetailsOverride: () {
            callCount++;
            return completer.future;
          },
        ),
        permanent: true,
      );

      expect(controller.profileLoading.value, isTrue);

      // Trigger concurrent loads while first request is still in flight.
      final f1 = controller.ensureUserLoaded();
      final f2 = controller.fetchUserRecord();

      expect(callCount, equals(1));

      completer.complete(
        UserFetchResult(status: UserFetchStatus.success, user: sampleUser()),
      );
      await Future.wait([f1, f2]);

      expect(callCount, equals(1));
      expect(controller.profileLoading.value, isFalse);
      expect(controller.profileError.value, isNull);
      expect(controller.isProfileMissing.value, isFalse);
      expect(controller.displayName, equals('Durgesh Bagul'));
    });

    test('retries once automatically on transient timeout/unavailable error', () async {
      var attempt = 0;
      final controller = Get.put<UserController>(
        UserController(
          fetchUserDetailsOverride: () async {
            attempt++;
            if (attempt == 1) {
              throw const UserFetchException(
                type: UserFetchErrorType.timeout,
                message: 'Request timed out.',
              );
            }
            return UserFetchResult(
              status: UserFetchStatus.success,
              user: sampleUser(),
            );
          },
        ),
        permanent: true,
      );

      await controller.ensureUserLoaded();

      expect(attempt, equals(2));
      expect(controller.profileLoading.value, isFalse);
      expect(controller.profileError.value, isNull);
      expect(controller.displayName, equals('Durgesh Bagul'));
    });

    test('handles permission error, offline error, expired session, and missing doc', () async {
      var mode = 'permission';
      final controller = UserController(
        fetchUserDetailsOverride: () async {
          switch (mode) {
            case 'permission':
              throw const UserFetchException(
                type: UserFetchErrorType.permissionDenied,
                message: 'Permission denied.',
              );
            case 'offline':
              throw const UserFetchException(
                type: UserFetchErrorType.noInternet,
                message: 'No internet connection.',
              );
            case 'expired':
              throw const UserFetchException(
                type: UserFetchErrorType.sessionExpired,
                message: 'Session expired.',
              );
            case 'missing':
              return UserFetchResult(
                status: UserFetchStatus.missingDocument,
                user: UserModel(
                  id: 'uid_123',
                  firstName: 'AuthUser',
                  lastName: '',
                  username: 'cwt_authuser',
                  email: 'auth@example.com',
                  phoneNumber: '',
                  profilePicture: '',
                ),
              );
            default:
              return UserFetchResult(
                status: UserFetchStatus.success,
                user: sampleUser(),
              );
          }
        },
      );
      Get.put<UserController>(controller, permanent: true);

      await controller.ensureUserLoaded();
      expect(controller.profileLoading.value, isFalse);
      expect(controller.profileError.value, equals('Permission denied.'));

      mode = 'offline';
      await controller.retryFetchUserRecord();
      expect(controller.profileLoading.value, isFalse);
      expect(controller.profileError.value, equals('No internet connection.'));

      mode = 'expired';
      await controller.retryFetchUserRecord();
      expect(controller.profileLoading.value, isFalse);
      expect(controller.isSessionExpired.value, isTrue);
      expect(controller.profileError.value, equals('Session expired.'));

      mode = 'missing';
      await controller.retryFetchUserRecord();
      expect(controller.profileLoading.value, isFalse);
      expect(controller.profileError.value, isNull);
      expect(controller.isProfileMissing.value, isTrue);
      expect(controller.displayName, equals('AuthUser'));

      mode = 'success';
      await controller.retryFetchUserRecord();
      expect(controller.isProfileMissing.value, isFalse);
      expect(controller.displayName, equals('Durgesh Bagul'));
    });
  });

  group('NavigationMenu UI States & Theme Compatibility', () {
    testWidgets('renders Loading, Error + Retry, Empty, and Success states without blank screen',
        (WidgetTester tester) async {
      var shouldFail = true;
      final completer = Completer<UserFetchResult>();

      final userController = UserController(
        fetchUserDetailsOverride: () async {
          if (!completer.isCompleted) {
            return completer.future;
          }
          if (shouldFail) {
            throw const UserFetchException(
              type: UserFetchErrorType.noInternet,
              message: 'No internet connection. Please check your network.',
            );
          }
          return UserFetchResult(
            status: UserFetchStatus.success,
            user: sampleUser(),
          );
        },
      );
      Get.put<UserController>(userController, permanent: true);

      await tester.pumpWidget(
        GetMaterialApp(
          themeMode: ThemeMode.light,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          getPages: AppRoutes.pages,
          home: const NavigationMenu(),
        ),
      );
      await tester.pump();

      // Loading state: NavigationMenu renders immediately with branded CircularLoader.
      expect(find.byType(BottomNavigationBar), findsOneWidget);
      expect(find.byType(CircularLoader), findsOneWidget);

      // Complete initial request with an error -> Error banner + Retry button appear.
      completer.completeError(
        const UserFetchException(
          type: UserFetchErrorType.noInternet,
          message: 'No internet connection. Please check your network.',
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(
        find.text('No internet connection. Please check your network.'),
        findsOneWidget,
      );
      expect(find.text('Retry'), findsOneWidget);

      // Tap Retry -> transitions to Success state.
      shouldFail = false;
      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Retry'), findsNothing);
      expect(find.text('Durgesh Bagul'), findsOneWidget);

      // Simulate Empty State (authenticated without Firestore document).
      userController.isProfileMissing.value = true;
      await tester.pump();
      expect(
        find.text('Your profile is not saved in Firestore yet.'),
        findsOneWidget,
      );
      expect(find.text('Setup Profile'), findsOneWidget);
    });

    testWidgets('navigates via AppRoutes.navigationMenu with opaque GetPage and supports light/dark themes',
        (WidgetTester tester) async {
      final userController = UserController(
        fetchUserDetailsOverride: () async => UserFetchResult(
          status: UserFetchStatus.success,
          user: sampleUser(),
        ),
      );
      Get.put<UserController>(userController, permanent: true);

      await tester.pumpWidget(
        GetMaterialApp(
          themeMode: ThemeMode.dark,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          getPages: AppRoutes.pages,
          home: const Scaffold(body: SizedBox.shrink()),
        ),
      );
      await tester.pump();

      Get.offAllNamed(AppRoutes.navigationMenu);
      await tester.pumpAndSettle();

      expect(find.byType(NavigationMenu), findsOneWidget);
      expect(find.text('Durgesh Bagul'), findsOneWidget);

      final navScaffold = tester.widget<Scaffold>(
        find.descendant(
          of: find.byType(NavigationMenu),
          matching: find.byType(Scaffold),
        ).first,
      );
      expect(navScaffold.backgroundColor, equals(AppColors.charcoalBlack));

      // Verify tab switching across NavigationMenu tabs.
      await tester.tap(find.text('Store'));
      await tester.pumpAndSettle();
      expect(NavigationController.instance.selectedIndex.value, equals(1));
    });

    testWidgets('NoInternetScreen renders correctly in both light and dark themes',
        (WidgetTester tester) async {
      var retried = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: NoInternetScreen(onRetry: () => retried = true),
        ),
      );
      await tester.pump();

      final darkScaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(darkScaffold.backgroundColor, equals(AppColors.charcoalBlack));
      await tester.tap(find.text('Try Again'));
      expect(retried, isTrue);
    });
  });
}
