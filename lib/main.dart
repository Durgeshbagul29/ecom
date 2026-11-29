import 'package:ecom/common/widgets/system_ui/app_system_ui_overlay.dart';
import 'package:ecom/data/repositories/AuthenticationRepository/authentication_repository.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ecom/ecom_app.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
// Firebase Configuration Package
import 'firebase_options.dart';

/// ---------- Entry Point Of Flutter App ----------
Future<void> main() async {
  /// Widgets flutter binding
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();

  /// System UI Mode Edge-to-Edge for modern Android & iOS
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final isDark =
      widgetsBinding.platformDispatcher.platformBrightness == Brightness.dark;
  SystemChrome.setSystemUIOverlayStyle(
    AppSystemUiOverlay.getOverlayStyle(isDark: isDark),
  );

  /// GetX Local Storage
  await GetStorage.init();

  /// Initialize Firebase & register permanent AuthenticationRepository
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  if (!Get.isRegistered<AuthenticationRepository>()) {
    Get.put<AuthenticationRepository>(
      AuthenticationRepository(),
      permanent: true,
    );
  }

  runApp(const EComApp());
}
