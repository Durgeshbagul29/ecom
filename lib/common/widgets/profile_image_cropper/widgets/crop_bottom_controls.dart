import 'package:ecom/utils/constants/app_text.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/image_cropper_constants.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:ecom/utils/theme/widgets/elevated_button_theme.dart';
import 'package:flutter/material.dart';

/// Bottom control panel for image cropping with a zoom slider and
/// Cancel, Reset, and Done actions.
class CropBottomControls extends StatelessWidget {
  const CropBottomControls({
    super.key,
    required this.zoom,
    this.minZoom = ImageCropperConstants.minZoom,
    this.maxZoom = ImageCropperConstants.maxZoom,
    required this.canInteract,
    required this.isBusy,
    required this.isDark,
    required this.foregroundColor,
    required this.onZoomChanged,
    this.onCancel,
    this.onReset,
    this.onConfirm,
    this.cancelLabel = AppText.cancel,
    this.resetLabel = AppText.reset,
    this.confirmLabel = AppText.done,
    this.busyLabel = AppText.saving,
  });

  final double zoom;
  final double minZoom;
  final double maxZoom;
  final bool canInteract;
  final bool isBusy;
  final bool isDark;
  final Color foregroundColor;
  final ValueChanged<double> onZoomChanged;
  final VoidCallback? onCancel;
  final VoidCallback? onReset;
  final VoidCallback? onConfirm;
  final String cancelLabel;
  final String resetLabel;
  final String confirmLabel;
  final String busyLabel;

  @override
  Widget build(BuildContext context) {
    final barBgColor = isDark ? AppColors.blackPrimary : AppColors.lightGrey;
    final secondaryIconColor =
        isDark ? AppColors.darkGrey : AppColors.textSecondary;
    final sliderInactiveColor = isDark ? AppColors.darkerGrey : AppColors.grey;
    final borderColor = isDark ? AppColors.dark : AppColors.borderSecondary;
    final textTheme = Theme.of(context).textTheme;
    final baseElevatedStyle = Theme.of(context).elevatedButtonTheme.style ??
        (isDark
            ? AppElevatedButtonTheme.darkElevatedButtonTheme.style
            : AppElevatedButtonTheme.lightElevatedButtonTheme.style);
    final confirmButtonStyle = baseElevatedStyle?.copyWith(
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(
          horizontal: AppSizes.md,
          vertical: AppSizes.cropActionButtonVerticalPadding,
        ),
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: barBgColor,
        border: Border(top: BorderSide(color: borderColor)),
      ),
      padding: const EdgeInsets.fromLTRB(
        AppSizes.md,
        AppSizes.sm,
        AppSizes.md,
        AppSizes.md,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(
                  Icons.zoom_out,
                  color: secondaryIconColor,
                  size: AppSizes.cropSliderIconSize,
                ),
                Expanded(
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: AppColors.primary,
                      inactiveTrackColor: sliderInactiveColor,
                      thumbColor: isDark ? AppColors.white : AppColors.primary,
                      overlayColor: AppColors.primary.withValues(
                        alpha: ImageCropperConstants.sliderOverlayAlpha,
                      ),
                    ),
                    child: Slider(
                      value: zoom.clamp(minZoom, maxZoom),
                      min: minZoom,
                      max: maxZoom,
                      onChanged: canInteract ? onZoomChanged : null,
                    ),
                  ),
                ),
                Icon(
                  Icons.zoom_in,
                  color: secondaryIconColor,
                  size: AppSizes.cropSliderIconSize,
                ),
              ],
            ),
            const SizedBox(height: AppSizes.xs),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: isBusy ? null : onCancel,
                  child: Text(
                    cancelLabel,
                    style: textTheme.bodyLarge?.copyWith(color: foregroundColor),
                  ),
                ),
                TextButton.icon(
                  onPressed: canInteract ? onReset : null,
                  icon: Icon(
                    Icons.refresh,
                    color: secondaryIconColor,
                    size: AppSizes.cropActionIconSize,
                  ),
                  label: Text(
                    resetLabel,
                    style:
                        textTheme.bodyLarge?.copyWith(color: secondaryIconColor),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: canInteract ? onConfirm : null,
                  style: confirmButtonStyle,
                  icon: isBusy
                      ? const SizedBox(
                          width: AppSizes.iconSm,
                          height: AppSizes.iconSm,
                          child: CircularProgressIndicator(
                            strokeWidth: AppSizes.cropLoaderStrokeWidth,
                            color: AppColors.white,
                          ),
                        )
                      : const Icon(
                          Icons.check,
                          size: AppSizes.cropActionIconSize,
                        ),
                  label: Text(isBusy ? busyLabel : confirmLabel),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
