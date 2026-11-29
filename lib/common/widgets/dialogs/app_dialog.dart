import 'package:ecom/utils/constants/app_text.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:ecom/utils/helpers/helper_functions.dart';
import 'package:ecom/utils/theme/widgets/elevated_button_theme.dart';
import 'package:ecom/utils/theme/widgets/outlined_button_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

/// Semantic variants supported by [AppDialog], mirroring [AppLoaders] snackbars.
enum AppDialogType {
  delete,
  warning,
  alert,
  success,
  error,
}

/// Reusable, theme-aware dialog widget for delete, warning, alert, success,
/// and error confirmations across the app.
class AppDialog extends StatelessWidget {
  const AppDialog({
    super.key,
    this.type = AppDialogType.alert,
    required this.title,
    required this.message,
    this.confirmText,
    this.cancelText,
    this.showCancelButton,
    this.onConfirm,
    this.onCancel,
    this.icon,
    this.accentColor,
    this.confirmButtonColor,
    this.autoDismiss = true,
  });

  const AppDialog.delete({
    super.key,
    required this.title,
    required this.message,
    this.confirmText = AppText.delete,
    this.cancelText = AppText.cancel,
    this.showCancelButton = true,
    this.onConfirm,
    this.onCancel,
    this.icon,
    this.accentColor,
    this.confirmButtonColor,
    this.autoDismiss = true,
  }) : type = AppDialogType.delete;

  const AppDialog.warning({
    super.key,
    required this.title,
    required this.message,
    this.confirmText = AppText.ok,
    this.cancelText = AppText.cancel,
    this.showCancelButton = false,
    this.onConfirm,
    this.onCancel,
    this.icon,
    this.accentColor,
    this.confirmButtonColor,
    this.autoDismiss = true,
  }) : type = AppDialogType.warning;

  const AppDialog.alert({
    super.key,
    required this.title,
    required this.message,
    this.confirmText = AppText.ok,
    this.cancelText = AppText.cancel,
    this.showCancelButton = false,
    this.onConfirm,
    this.onCancel,
    this.icon,
    this.accentColor,
    this.confirmButtonColor,
    this.autoDismiss = true,
  }) : type = AppDialogType.alert;

  const AppDialog.success({
    super.key,
    required this.title,
    required this.message,
    this.confirmText = AppText.ok,
    this.cancelText = AppText.cancel,
    this.showCancelButton = false,
    this.onConfirm,
    this.onCancel,
    this.icon,
    this.accentColor,
    this.confirmButtonColor,
    this.autoDismiss = true,
  }) : type = AppDialogType.success;

  const AppDialog.error({
    super.key,
    required this.title,
    required this.message,
    this.confirmText = AppText.ok,
    this.cancelText = AppText.cancel,
    this.showCancelButton = false,
    this.onConfirm,
    this.onCancel,
    this.icon,
    this.accentColor,
    this.confirmButtonColor,
    this.autoDismiss = true,
  }) : type = AppDialogType.error;

  final AppDialogType type;
  final String title;
  final String message;
  final String? confirmText;
  final String? cancelText;
  final bool? showCancelButton;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;
  final IconData? icon;
  final Color? accentColor;
  final Color? confirmButtonColor;
  final bool autoDismiss;

  /// Shows a configurable [AppDialog] using [context] or GetX's overlay context.
  static Future<bool?> show({
    BuildContext? context,
    AppDialogType type = AppDialogType.alert,
    required String title,
    required String message,
    String? confirmText,
    String? cancelText,
    bool? showCancelButton,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
    IconData? icon,
    Color? accentColor,
    Color? confirmButtonColor,
    bool barrierDismissible = true,
    bool autoDismiss = true,
  }) {
    final targetContext = context ?? Get.overlayContext ?? Get.context;
    if (targetContext == null) return Future<bool?>.value(null);

    return showDialog<bool>(
      context: targetContext,
      barrierDismissible: barrierDismissible,
      builder: (_) => AppDialog(
        type: type,
        title: title,
        message: message,
        confirmText: confirmText,
        cancelText: cancelText,
        showCancelButton: showCancelButton,
        onConfirm: onConfirm,
        onCancel: onCancel,
        icon: icon,
        accentColor: accentColor,
        confirmButtonColor: confirmButtonColor,
        autoDismiss: autoDismiss,
      ),
    );
  }

  /// Shows a destructive delete confirmation dialog.
  static Future<bool?> showDelete({
    BuildContext? context,
    required String title,
    required String message,
    String confirmText = AppText.delete,
    String cancelText = AppText.cancel,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
    bool barrierDismissible = true,
  }) {
    return show(
      context: context,
      type: AppDialogType.delete,
      title: title,
      message: message,
      confirmText: confirmText,
      cancelText: cancelText,
      showCancelButton: true,
      onConfirm: onConfirm,
      onCancel: onCancel,
      barrierDismissible: barrierDismissible,
    );
  }

  /// Shows a warning dialog with an optional cancel action.
  static Future<bool?> showWarning({
    BuildContext? context,
    required String title,
    required String message,
    String confirmText = AppText.ok,
    String? cancelText,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
    bool barrierDismissible = true,
  }) {
    return show(
      context: context,
      type: AppDialogType.warning,
      title: title,
      message: message,
      confirmText: confirmText,
      cancelText: cancelText ?? AppText.cancel,
      showCancelButton: cancelText != null,
      onConfirm: onConfirm,
      onCancel: onCancel,
      barrierDismissible: barrierDismissible,
    );
  }

  /// Shows a general alert/info dialog with an optional cancel action.
  static Future<bool?> showAlert({
    BuildContext? context,
    required String title,
    required String message,
    String confirmText = AppText.ok,
    String? cancelText,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
    bool barrierDismissible = true,
  }) {
    return show(
      context: context,
      type: AppDialogType.alert,
      title: title,
      message: message,
      confirmText: confirmText,
      cancelText: cancelText ?? AppText.cancel,
      showCancelButton: cancelText != null,
      onConfirm: onConfirm,
      onCancel: onCancel,
      barrierDismissible: barrierDismissible,
    );
  }

  /// Shows a success dialog.
  static Future<bool?> showSuccess({
    BuildContext? context,
    required String title,
    required String message,
    String confirmText = AppText.ok,
    String? cancelText,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
    bool barrierDismissible = true,
  }) {
    return show(
      context: context,
      type: AppDialogType.success,
      title: title,
      message: message,
      confirmText: confirmText,
      cancelText: cancelText ?? AppText.cancel,
      showCancelButton: cancelText != null,
      onConfirm: onConfirm,
      onCancel: onCancel,
      barrierDismissible: barrierDismissible,
    );
  }

  /// Shows an error dialog.
  static Future<bool?> showError({
    BuildContext? context,
    required String title,
    required String message,
    String confirmText = AppText.ok,
    String? cancelText,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
    bool barrierDismissible = true,
  }) {
    return show(
      context: context,
      type: AppDialogType.error,
      title: title,
      message: message,
      confirmText: confirmText,
      cancelText: cancelText ?? AppText.cancel,
      showCancelButton: cancelText != null,
      onConfirm: onConfirm,
      onCancel: onCancel,
      barrierDismissible: barrierDismissible,
    );
  }

  /// Resolves the default icon, accent color, confirm label, and cancel visibility for [type].
  ({IconData icon, Color color, String defaultConfirmText, bool defaultCancel})
      _resolveDefaults() {
    return switch (type) {
      AppDialogType.delete => (
          icon: Iconsax.trash,
          color: AppColors.error,
          defaultConfirmText: AppText.delete,
          defaultCancel: true,
        ),
      AppDialogType.warning => (
          icon: Iconsax.warning_2,
          color: AppColors.warning,
          defaultConfirmText: AppText.ok,
          defaultCancel: false,
        ),
      AppDialogType.alert => (
          icon: Iconsax.info_circle,
          color: AppColors.info,
          defaultConfirmText: AppText.ok,
          defaultCancel: false,
        ),
      AppDialogType.success => (
          icon: Iconsax.tick_circle,
          color: AppColors.success,
          defaultConfirmText: AppText.ok,
          defaultCancel: false,
        ),
      AppDialogType.error => (
          icon: Iconsax.close_circle,
          color: AppColors.error,
          defaultConfirmText: AppText.ok,
          defaultCancel: false,
        ),
    };
  }

  /// Builds the themed dialog card with icon badge, copy, and action buttons.
  @override
  Widget build(BuildContext context) {
    final isDark = AppHelperFunctions.isDarkMode(context);
    final theme = Theme.of(context);
    final dialogTheme = theme.dialogTheme;
    final defaults = _resolveDefaults();
    final resolvedIcon = icon ?? defaults.icon;
    final resolvedAccentColor = accentColor ?? defaults.color;
    final resolvedConfirmColor = confirmButtonColor ?? resolvedAccentColor;
    final resolvedConfirmText = confirmText ?? defaults.defaultConfirmText;
    final hasCancel = showCancelButton ?? defaults.defaultCancel;
    final resolvedCancelText = cancelText ?? AppText.cancel;

    final dialogBgColor = dialogTheme.backgroundColor ??
        (isDark ? AppColors.cardBlack : AppColors.white);
    final baseElevatedStyle = theme.elevatedButtonTheme.style ??
        (isDark
            ? AppElevatedButtonTheme.darkElevatedButtonTheme.style
            : AppElevatedButtonTheme.lightElevatedButtonTheme.style);
    final confirmButtonStyle = baseElevatedStyle?.copyWith(
      backgroundColor: WidgetStatePropertyAll(resolvedConfirmColor),
      foregroundColor: const WidgetStatePropertyAll(AppColors.textWhite),
      side: WidgetStatePropertyAll(BorderSide(color: resolvedConfirmColor)),
    );
    final cancelButtonStyle = theme.outlinedButtonTheme.style ??
        (isDark
            ? AppOutlinedButtonTheme.darkOutlinedButtonTheme.style
            : AppOutlinedButtonTheme.lightOutlinedButtonTheme.style);

    final confirmButton = ElevatedButton(
      onPressed: () {
        if (autoDismiss) {
          Navigator.of(context).pop(true);
        }
        onConfirm?.call();
      },
      style: confirmButtonStyle,
      child: Text(resolvedConfirmText),
    );

    final cancelButton = OutlinedButton(
      onPressed: () {
        if (autoDismiss) {
          Navigator.of(context).pop(false);
        }
        onCancel?.call();
      },
      style: cancelButtonStyle,
      child: Text(resolvedCancelText),
    );

    return Dialog(
      backgroundColor: dialogBgColor,
      surfaceTintColor: dialogTheme.surfaceTintColor ?? Colors.transparent,
      shape: dialogTheme.shape ??
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
          ),
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSizes.defaultSpace),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.defaultSpace),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: AppSizes.imgSm,
              height: AppSizes.imgSm,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: resolvedAccentColor.withValues(
                  alpha: AppColors.darkContainer.a,
                ),
              ),
              child: Icon(
                resolvedIcon,
                color: resolvedAccentColor,
                size: AppSizes.iconMd,
              ),
            ),
            const SizedBox(height: AppSizes.spaceBtwItems),
            Text(
              title,
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            if (message.isNotEmpty) ...[
              const SizedBox(height: AppSizes.sm),
              Text(
                message,
                style: theme.textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: AppSizes.spaceBtwSections),
            if (hasCancel)
              Row(
                children: [
                  Expanded(child: cancelButton),
                  const SizedBox(width: AppSizes.spaceBtwItems),
                  Expanded(child: confirmButton),
                ],
              )
            else
              SizedBox(width: double.infinity, child: confirmButton),
          ],
        ),
      ),
    );
  }
}
