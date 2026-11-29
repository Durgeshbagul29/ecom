import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:ecom/common/widgets/screens/no_internet_screen.dart';
import 'package:ecom/routes/app_routes.dart';
import 'package:ecom/utils/popups/loaders.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// ---------------------------------------------------------------------------
/// NetworkManager
/// ---------------------------------------------------------------------------
/// Manages network connectivity status in the app.
/// - Monitors real-time connection changes.
/// - Displays warning popup / offline screen when the connection is lost.
/// - Provides a method to manually check connection status.
/// ---------------------------------------------------------------------------
class NetworkManager extends GetxController {
  static NetworkManager get instance => Get.isRegistered<NetworkManager>()
      ? Get.find<NetworkManager>()
      : Get.put<NetworkManager>(NetworkManager(), permanent: true);

  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  final Rx<ConnectivityResult> _connectionStatus = ConnectivityResult.none.obs;
  bool _isNoInternetVisible = false;

  @override
  void onInit() {
    super.onInit();
    try {
      _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
        (List<ConnectivityResult> results) {
          final result = results.firstWhere(
            (r) => r != ConnectivityResult.none,
            orElse: () => ConnectivityResult.none,
          );
          _updateConnectionStatus(result);
        },
        onError: (_) {},
      );
    } catch (_) {
      // Ignore platform channel errors in isolated test environments.
    }
  }

  /// Handles connectivity updates and user feedback safely after app routing settles.
  Future<void> _updateConnectionStatus(ConnectivityResult result) async {
    _connectionStatus.value = result;

    if (result == ConnectivityResult.none) {
      Future.delayed(const Duration(milliseconds: 300), () async {
        final navigatorState = Get.key.currentState;
        if (navigatorState == null || !navigatorState.mounted) return;

        // Avoid interrupting the startup splash route before initial redirect completes.
        final currentRoute = Get.currentRoute;
        if (currentRoute.isEmpty || currentRoute == '/') return;

        final connected = await isConnected();
        if (connected) return;

        if (Get.currentRoute != AppRoutes.noInternet &&
            !_isNoInternetVisible) {
          _isNoInternetVisible = true;
          try {
            await Get.to(
              () => NoInternetScreen(
                onRetry: () async {
                  final reconnected = await isConnected();
                  if (reconnected) {
                    if (Get.currentRoute == AppRoutes.noInternet) {
                      Get.back();
                    }
                  } else {
                    AppLoaders.warningSnackBar(
                      title: 'Still Offline',
                      message:
                          'Unable to reconnect. Please verify your internet settings.',
                    );
                  }
                },
              ),
              routeName: AppRoutes.noInternet,
            );
          } finally {
            _isNoInternetVisible = false;
          }
        }
      });
    } else {
      if (Get.currentRoute == AppRoutes.noInternet) {
        Get.back();
        AppLoaders.successSnackBar(
          title: 'Back Online',
          message: 'Your connection has been restored.',
        );
      }
    }
  }

  /// Manually checks if the device has an active internet connection.
  Future<bool> isConnected() async {
    try {
      final results = await _connectivity.checkConnectivity();
      return results.any((result) => result != ConnectivityResult.none);
    } on PlatformException catch (_) {
      return false;
    } catch (_) {
      return false;
    }
  }

  @override
  void onClose() {
    _connectivitySubscription?.cancel();
    super.onClose();
  }
}

