import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:ecom/common/widgets/profile_image_cropper/widgets/square_crop_overlay.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/image_cropper_constants.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:flutter/material.dart';

/// Interactive crop canvas supporting pan, pinch-zoom, double-tap zoom,
/// rotation display, loading/error states, and a fixed square crop overlay.
class CropImageWorkspace extends StatelessWidget {
  const CropImageWorkspace({
    super.key,
    required this.image,
    required this.loadError,
    required this.isDark,
    required this.foregroundColor,
    required this.zoom,
    required this.offset,
    required this.quarterTurns,
    required this.computeBaseDisplaySize,
    required this.clampOffset,
    required this.onCropBoxSizeChanged,
    required this.onScaleStart,
    required this.onScaleUpdate,
    required this.onDoubleTap,
    this.showGrid = true,
    this.showCircleGuide = true,
  });

  final ui.Image? image;
  final String? loadError;
  final bool isDark;
  final Color foregroundColor;
  final double zoom;
  final Offset offset;
  final int quarterTurns;
  final Size Function(double cropBoxSize) computeBaseDisplaySize;
  final Offset Function(Offset offset, double zoom, double cropBoxSize)
      clampOffset;
  final ValueChanged<double> onCropBoxSizeChanged;
  final GestureScaleStartCallback onScaleStart;
  final void Function(ScaleUpdateDetails details, Size areaSize) onScaleUpdate;
  final VoidCallback onDoubleTap;
  final bool showGrid;
  final bool showCircleGuide;

  @override
  Widget build(BuildContext context) {
    if (loadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.lg),
          child: Text(
            loadError!,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: foregroundColor),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    if (image == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final areaSize = constraints.biggest;
        final cropBoxSize = math
            .min(
              areaSize.width - AppSizes.lg,
              areaSize.height - AppSizes.lg,
            )
            .clamp(AppSizes.cropBoxMinSize, AppSizes.cropBoxMaxSize);
        onCropBoxSizeChanged(cropBoxSize);

        final baseSize = computeBaseDisplaySize(cropBoxSize);
        final clampedOffset = clampOffset(offset, zoom, cropBoxSize);

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onScaleStart: onScaleStart,
          onScaleUpdate: (details) => onScaleUpdate(details, areaSize),
          onDoubleTap: onDoubleTap,
          child: ClipRect(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Center(
                  child: OverflowBox(
                    maxWidth: double.infinity,
                    maxHeight: double.infinity,
                    child: Transform.translate(
                      offset: clampedOffset,
                      child: SizedBox(
                        width: baseSize.width * zoom,
                        height: baseSize.height * zoom,
                        child: RotatedBox(
                          quarterTurns: quarterTurns,
                          child: RawImage(
                            image: image,
                            fit: BoxFit.fill,
                            filterQuality: FilterQuality.high,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SquareCropOverlay(
                  cropBoxSize: cropBoxSize,
                  size: areaSize,
                  showGrid: showGrid,
                  showCircleGuide: showCircleGuide,
                  scrimColor: AppColors.black.withValues(
                    alpha: isDark
                        ? ImageCropperConstants.darkScrimAlpha
                        : ImageCropperConstants.lightScrimAlpha,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
