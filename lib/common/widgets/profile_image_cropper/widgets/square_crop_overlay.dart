import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/image_cropper_constants.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:flutter/material.dart';

/// Non-interactive overlay rendering a fixed 1:1 square crop frame,
/// optional rule-of-thirds grid, circular avatar guide, and corner brackets.
class SquareCropOverlay extends StatelessWidget {
  const SquareCropOverlay({
    super.key,
    required this.cropBoxSize,
    required this.scrimColor,
    this.frameColor = AppColors.white,
    this.showGrid = true,
    this.showCircleGuide = true,
    this.showCornerBrackets = true,
    this.size = Size.infinite,
  });

  final double cropBoxSize;
  final Color scrimColor;
  final Color frameColor;
  final bool showGrid;
  final bool showCircleGuide;
  final bool showCornerBrackets;
  final Size size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        size: size,
        painter: SquareCropOverlayPainter(
          cropBoxSize: cropBoxSize,
          scrimColor: scrimColor,
          frameColor: frameColor,
          showGrid: showGrid,
          showCircleGuide: showCircleGuide,
          showCornerBrackets: showCornerBrackets,
        ),
      ),
    );
  }
}

/// CustomPainter for [SquareCropOverlay].
class SquareCropOverlayPainter extends CustomPainter {
  const SquareCropOverlayPainter({
    required this.cropBoxSize,
    required this.scrimColor,
    this.frameColor = AppColors.white,
    this.showGrid = true,
    this.showCircleGuide = true,
    this.showCornerBrackets = true,
  });

  final double cropBoxSize;
  final Color scrimColor;
  final Color frameColor;
  final bool showGrid;
  final bool showCircleGuide;
  final bool showCornerBrackets;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final cropRect = Rect.fromCenter(
      center: center,
      width: cropBoxSize,
      height: cropBoxSize,
    );

    // Dim everything outside the fixed square crop box.
    final overlayPath = Path()
      ..addRect(Offset.zero & size)
      ..addRect(cropRect)
      ..fillType = PathFillType.evenOdd;

    canvas.drawPath(
      overlayPath,
      Paint()..color = scrimColor,
    );

    if (showGrid) {
      final gridPaint = Paint()
        ..color = frameColor.withValues(alpha: ImageCropperConstants.gridLineAlpha)
        ..strokeWidth = AppSizes.cropGridStrokeWidth;

      final divisionStep = cropBoxSize / ImageCropperConstants.gridDivisions;
      for (int i = 1; i < ImageCropperConstants.gridDivisions; i++) {
        final dx = cropRect.left + divisionStep * i;
        final dy = cropRect.top + divisionStep * i;
        canvas.drawLine(
          Offset(dx, cropRect.top),
          Offset(dx, cropRect.bottom),
          gridPaint,
        );
        canvas.drawLine(
          Offset(cropRect.left, dy),
          Offset(cropRect.right, dy),
          gridPaint,
        );
      }
    }

    if (showCircleGuide) {
      final circleGuidePaint = Paint()
        ..color =
            frameColor.withValues(alpha: ImageCropperConstants.circleGuideAlpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = AppSizes.cropCircleGuideStrokeWidth;
      canvas.drawCircle(center, cropBoxSize / 2, circleGuidePaint);
    }

    // Crisp border around the fixed square crop box.
    final borderPaint = Paint()
      ..color = frameColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSizes.cropBorderStrokeWidth;
    canvas.drawRect(cropRect, borderPaint);

    if (showCornerBrackets) {
      const cornerLen = AppSizes.cropCornerLength;
      final cornerPaint = Paint()
        ..color = frameColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = AppSizes.cropCornerStrokeWidth
        ..strokeCap = StrokeCap.square;

      // Top-left
      canvas.drawLine(
        cropRect.topLeft,
        cropRect.topLeft + const Offset(cornerLen, 0),
        cornerPaint,
      );
      canvas.drawLine(
        cropRect.topLeft,
        cropRect.topLeft + const Offset(0, cornerLen),
        cornerPaint,
      );
      // Top-right
      canvas.drawLine(
        cropRect.topRight,
        cropRect.topRight + const Offset(-cornerLen, 0),
        cornerPaint,
      );
      canvas.drawLine(
        cropRect.topRight,
        cropRect.topRight + const Offset(0, cornerLen),
        cornerPaint,
      );
      // Bottom-left
      canvas.drawLine(
        cropRect.bottomLeft,
        cropRect.bottomLeft + const Offset(cornerLen, 0),
        cornerPaint,
      );
      canvas.drawLine(
        cropRect.bottomLeft,
        cropRect.bottomLeft + const Offset(0, -cornerLen),
        cornerPaint,
      );
      // Bottom-right
      canvas.drawLine(
        cropRect.bottomRight,
        cropRect.bottomRight + const Offset(-cornerLen, 0),
        cornerPaint,
      );
      canvas.drawLine(
        cropRect.bottomRight,
        cropRect.bottomRight + const Offset(0, -cornerLen),
        cornerPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant SquareCropOverlayPainter oldDelegate) =>
      oldDelegate.cropBoxSize != cropBoxSize ||
      oldDelegate.scrimColor != scrimColor ||
      oldDelegate.frameColor != frameColor ||
      oldDelegate.showGrid != showGrid ||
      oldDelegate.showCircleGuide != showCircleGuide ||
      oldDelegate.showCornerBrackets != showCornerBrackets;
}
