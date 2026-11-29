import 'package:flutter/material.dart';

/// Full-screen interactive viewport supporting pinch-zoom and double-tap zoom.
class ZoomableImageView extends StatefulWidget {
  const ZoomableImageView({
    super.key,
    required this.child,
    this.minScale = 1.0,
    this.maxScale = 4.0,
    this.doubleTapScale = 2.5,
  });

  final Widget child;
  final double minScale;
  final double maxScale;
  final double doubleTapScale;

  @override
  State<ZoomableImageView> createState() => _ZoomableImageViewState();
}

class _ZoomableImageViewState extends State<ZoomableImageView> {
  final TransformationController _transformationController =
      TransformationController();
  Offset? _doubleTapLocalPosition;

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _handleDoubleTap() {
    final currentScale = _transformationController.value.getMaxScaleOnAxis();
    if (currentScale > widget.minScale + 0.05) {
      _transformationController.value = Matrix4.identity();
      return;
    }

    final targetScale = widget.doubleTapScale.clamp(
      widget.minScale,
      widget.maxScale,
    );
    final tapPos = _doubleTapLocalPosition ?? Offset.zero;
    final zoomed = Matrix4.identity()
      ..translateByDouble(
        -tapPos.dx * (targetScale - 1),
        -tapPos.dy * (targetScale - 1),
        0,
        1,
      )
      ..scaleByDouble(targetScale, targetScale, 1, 1);
    _transformationController.value = zoomed;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTapDown: (details) =>
          _doubleTapLocalPosition = details.localPosition,
      onDoubleTap: _handleDoubleTap,
      child: InteractiveViewer(
        transformationController: _transformationController,
        minScale: widget.minScale,
        maxScale: widget.maxScale,
        child: SizedBox.expand(
          child: SafeArea(
            child: Center(child: widget.child),
          ),
        ),
      ),
    );
  }
}
