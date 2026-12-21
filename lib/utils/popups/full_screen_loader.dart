import 'package:ecom/common/widgets/loaders/animation_loader.dart';
import 'package:ecom/common/widgets/system_ui/app_system_ui_overlay.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// A utility class for managing a full-screen loading dialog.
class FullScreenLoader {
  /// Open a full-screen loading dialog with a given text and animation.
  /// This method doesn’t return anything.
  ///
  /// Parameters:
  /// - [text]: The text to be displayed in the loading dialog.
  /// - [animation]: The Lottie animation to be shown.
  static void openLoadingDialog(String text, String animation) {
    final overlayContext = Get.overlayContext;
    if (overlayContext == null) return;

    showDialog(
      context: overlayContext, // Use Get.overlayContext for overlay dialogs
      barrierDismissible: false, // The dialog can’t be dismissed by tapping outside it
      barrierColor: Colors.transparent, // Avoid dark scrim bleeding behind system bars
      useSafeArea: false, // Let background cover the entire screen edge-to-edge
      builder: (dialogContext) {
        final backgroundColor = Theme.of(dialogContext).scaffoldBackgroundColor;

        return PopScope(
          canPop: false, // Disable popping with the back button
          child: AppSystemUiOverlay(
            child: Scaffold(
              backgroundColor: backgroundColor,
              resizeToAvoidBottomInset: false,
              body: SafeArea(
                child: SizedBox.expand(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(AppSizes.defaultSpace),
                      child: AnimationLoaderWidget(
                        text: text,
                        animation: animation,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Stop the currently open loading dialog.
  /// This method doesn't return anything.
  static void stopLoading() {
    final overlayContext = Get.overlayContext;
    if (overlayContext != null && Navigator.of(overlayContext).canPop()) {
      Navigator.of(overlayContext).pop(); // Close the dialog using the Navigator
    }
  }
}
