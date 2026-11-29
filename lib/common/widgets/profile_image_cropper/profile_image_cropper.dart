import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:ecom/common/widgets/profile_image_cropper/widgets/crop_app_bar.dart';
import 'package:ecom/common/widgets/profile_image_cropper/widgets/crop_bottom_controls.dart';
import 'package:ecom/common/widgets/profile_image_cropper/widgets/crop_image_workspace.dart';
import 'package:ecom/common/widgets/system_ui/app_system_ui_overlay.dart';
import 'package:ecom/data/services/cloudinary_service.dart';
import 'package:ecom/utils/constants/app_text.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/image_cropper_constants.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:ecom/utils/helpers/helper_functions.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

/// Fixed-square theme-aware image cropper screen.
///
/// Lets the user pan, pinch-zoom, slider-zoom, and rotate the picked photo
/// inside a fixed 1:1 square frame, then exports a high-resolution lossless PNG
/// without aggressive compression.
class ProfileImageCropper extends StatefulWidget {
  const ProfileImageCropper({
    super.key,
    required this.imageFile,
    this.title = AppText.moveAndScale,
    this.showGrid = true,
    this.showCircleGuide = true,
    this.minZoom = ImageCropperConstants.minZoom,
    this.maxZoom = ImageCropperConstants.maxZoom,
    this.maxExportDimension = ImageCropperConstants.maxExportDimension,
  });

  final XFile imageFile;
  final String title;
  final bool showGrid;
  final bool showCircleGuide;
  final double minZoom;
  final double maxZoom;
  final int maxExportDimension;

  static Future<XFile?> show(
    BuildContext context, {
    required XFile imageFile,
    String title = AppText.moveAndScale,
    bool showGrid = true,
    bool showCircleGuide = true,
  }) {
    return Navigator.of(context).push<XFile?>(
      MaterialPageRoute<XFile?>(
        fullscreenDialog: true,
        builder: (_) => ProfileImageCropper(
          imageFile: imageFile,
          title: title,
          showGrid: showGrid,
          showCircleGuide: showCircleGuide,
        ),
      ),
    );
  }

  @override
  State<ProfileImageCropper> createState() => _ProfileImageCropperState();
}

class _ProfileImageCropperState extends State<ProfileImageCropper> {
  ui.Image? _uiImage;
  String? _loadError;
  bool _isExporting = false;

  late double _zoom;
  Offset _offset = Offset.zero;
  int _quarterTurns = 0;

  late double _startZoom;
  Offset _startOffset = Offset.zero;
  Offset _startFocalPoint = Offset.zero;
  double _currentCropBoxSize = AppSizes.cropBoxDefaultSize;

  @override
  void initState() {
    super.initState();
    _zoom = widget.minZoom;
    _startZoom = widget.minZoom;
    _loadImage();
  }

  @override
  void dispose() {
    _uiImage?.dispose();
    super.dispose();
  }

  Future<void> _loadImage() async {
    ui.ImmutableBuffer? buffer;
    ui.ImageDescriptor? descriptor;
    ui.Codec? codec;
    try {
      final bytes = await widget.imageFile.readAsBytes();
      if (CloudinaryService.detectPngOrJpgExtension(bytes) == null) {
        if (!mounted) return;
        setState(() {
          _loadError = AppText.unsupportedImageFormatMessage;
        });
        return;
      }
      buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
      descriptor = await ui.ImageDescriptor.encoded(buffer);

      const maxDecodeDim = ImageCropperConstants.maxDecodeDimension;
      if (descriptor.width > maxDecodeDim || descriptor.height > maxDecodeDim) {
        final targetWidth =
            descriptor.width >= descriptor.height ? maxDecodeDim : null;
        final targetHeight =
            descriptor.height > descriptor.width ? maxDecodeDim : null;
        codec = await descriptor.instantiateCodec(
          targetWidth: targetWidth,
          targetHeight: targetHeight,
        );
      } else {
        codec = await ui.instantiateImageCodec(bytes);
      }

      final frame = await codec.getNextFrame();

      if (!mounted) {
        frame.image.dispose();
        return;
      }

      setState(() {
        _uiImage = frame.image;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadError = AppText.unableToLoadImageMessage;
      });
    } finally {
      codec?.dispose();
      descriptor?.dispose();
      buffer?.dispose();
    }
  }

  Size _baseDisplaySize(double cropBoxSize) {
    final image = _uiImage!;
    final isQuarterTurnOdd = _quarterTurns % 2 == 1;
    final effectiveW =
        (isQuarterTurnOdd ? image.height : image.width).toDouble();
    final effectiveH =
        (isQuarterTurnOdd ? image.width : image.height).toDouble();

    final baseScale = effectiveW >= effectiveH
        ? cropBoxSize / effectiveH
        : cropBoxSize / effectiveW;

    return Size(effectiveW * baseScale, effectiveH * baseScale);
  }

  Offset _clampOffset(Offset offset, double zoom, double cropBoxSize) {
    if (_uiImage == null) return Offset.zero;
    final baseSize = _baseDisplaySize(cropBoxSize);
    final scaledW = baseSize.width * zoom;
    final scaledH = baseSize.height * zoom;
    final maxDx = math.max(0.0, (scaledW - cropBoxSize) / 2);
    final maxDy = math.max(0.0, (scaledH - cropBoxSize) / 2);

    return Offset(
      offset.dx.clamp(-maxDx, maxDx),
      offset.dy.clamp(-maxDy, maxDy),
    );
  }

  void _onScaleStart(ScaleStartDetails details) {
    _startZoom = _zoom;
    _startOffset = _offset;
    _startFocalPoint = details.localFocalPoint;
  }

  void _onScaleUpdate(ScaleUpdateDetails details, Size areaSize) {
    if (_uiImage == null || _isExporting) return;

    final newZoom =
        (_startZoom * details.scale).clamp(widget.minZoom, widget.maxZoom);
    final zoomRatio = newZoom / _startZoom;
    final boxCenter = Offset(areaSize.width / 2, areaSize.height / 2);
    final focalFromCenter = _startFocalPoint - boxCenter;
    final panDelta = details.localFocalPoint - _startFocalPoint;

    final rawOffset = panDelta +
        focalFromCenter -
        (focalFromCenter - _startOffset) * zoomRatio;

    setState(() {
      _zoom = newZoom;
      _offset = _clampOffset(rawOffset, newZoom, _currentCropBoxSize);
    });
  }

  void _onDoubleTap() {
    if (_uiImage == null || _isExporting) return;
    setState(() {
      if (_zoom > ImageCropperConstants.doubleTapZoomResetThreshold) {
        _zoom = widget.minZoom;
        _offset = Offset.zero;
      } else {
        _zoom = ImageCropperConstants.doubleTapZoom
            .clamp(widget.minZoom, widget.maxZoom);
        _offset = _clampOffset(_offset * _zoom, _zoom, _currentCropBoxSize);
      }
    });
  }

  void _onZoomSliderChanged(double newZoom) {
    if (_uiImage == null || _isExporting) return;
    final clampedZoom = newZoom.clamp(widget.minZoom, widget.maxZoom);
    final zoomRatio = clampedZoom / _zoom;
    setState(() {
      _zoom = clampedZoom;
      _offset = _clampOffset(
        _offset * zoomRatio,
        clampedZoom,
        _currentCropBoxSize,
      );
    });
  }

  void _rotateRight() {
    if (_uiImage == null || _isExporting) return;
    setState(() {
      _quarterTurns =
          (_quarterTurns + 1) % ImageCropperConstants.quarterTurnsFullCircle;
      _offset = _clampOffset(_offset, _zoom, _currentCropBoxSize);
    });
  }

  void _resetTransform() {
    if (_uiImage == null || _isExporting) return;
    setState(() {
      _zoom = widget.minZoom;
      _offset = Offset.zero;
      _quarterTurns = 0;
    });
  }

  Future<Uint8List?> _renderCroppedPng({
    required ui.Image image,
    required double cropX,
    required double cropY,
    required double cropSize,
    required int outSize,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(
      recorder,
      Rect.fromLTWH(0, 0, outSize.toDouble(), outSize.toDouble()),
    );

    final scale = outSize / cropSize;
    canvas.scale(scale, scale);
    canvas.translate(-cropX, -cropY);

    final imgW = image.width.toDouble();
    final imgH = image.height.toDouble();

    switch (_quarterTurns) {
      case 1:
        canvas.translate(imgH, 0);
        canvas.rotate(math.pi / 2);
        break;
      case 2:
        canvas.translate(imgW, imgH);
        canvas.rotate(math.pi);
        break;
      case 3:
        canvas.translate(0, imgW);
        canvas.rotate(-math.pi / 2);
        break;
      default:
        break;
    }

    canvas.drawImage(
      image,
      Offset.zero,
      Paint()..filterQuality = FilterQuality.high,
    );

    final picture = recorder.endRecording();
    final croppedImage = await picture.toImage(outSize, outSize);
    picture.dispose();

    try {
      final byteData = await croppedImage.toByteData(
        format: ui.ImageByteFormat.png,
      );
      return byteData?.buffer.asUint8List();
    } finally {
      croppedImage.dispose();
    }
  }

  Future<void> _cropAndReturn() async {
    final image = _uiImage;
    if (image == null || _isExporting) return;

    setState(() => _isExporting = true);

    try {
      final cropBoxSize = _currentCropBoxSize;
      final baseSize = _baseDisplaySize(cropBoxSize);
      final scaledW = baseSize.width * _zoom;
      final scaledH = baseSize.height * _zoom;

      final isQuarterTurnOdd = _quarterTurns % 2 == 1;
      final effectiveW =
          (isQuarterTurnOdd ? image.height : image.width).toDouble();
      final effectiveH =
          (isQuarterTurnOdd ? image.width : image.height).toDouble();

      final imgLeft = _offset.dx - scaledW / 2;
      final imgTop = _offset.dy - scaledH / 2;

      final normLeft = ((-cropBoxSize / 2 - imgLeft) / scaledW).clamp(0.0, 1.0);
      final normTop = ((-cropBoxSize / 2 - imgTop) / scaledH).clamp(0.0, 1.0);
      final normSizeX = (cropBoxSize / scaledW).clamp(0.0, 1.0 - normLeft);
      final normSizeY = (cropBoxSize / scaledH).clamp(0.0, 1.0 - normTop);

      final cropX = normLeft * effectiveW;
      final cropY = normTop * effectiveH;
      final cropSize = math.min(normSizeX * effectiveW, normSizeY * effectiveH);

      final targetDimension =
          cropSize.round().clamp(1, widget.maxExportDimension);

      Uint8List? pngBytes = await _renderCroppedPng(
        image: image,
        cropX: cropX,
        cropY: cropY,
        cropSize: cropSize,
        outSize: targetDimension,
      );

      if (pngBytes != null &&
          pngBytes.lengthInBytes > ImageCropperConstants.maxSafePngBytes &&
          targetDimension > ImageCropperConstants.fallbackExportDimension) {
        pngBytes = await _renderCroppedPng(
          image: image,
          cropX: cropX,
          cropY: cropY,
          cropSize: cropSize,
          outSize: ImageCropperConstants.fallbackExportDimension,
        );
      }

      if (!mounted) return;
      if (pngBytes == null) {
        setState(() => _isExporting = false);
        return;
      }

      final fileName =
          '${ImageCropperConstants.exportedFilePrefix}${DateTime.now().millisecondsSinceEpoch}${ImageCropperConstants.exportedFileExtension}';

      late final XFile croppedXFile;
      if (kIsWeb) {
        croppedXFile = XFile.fromData(
          pngBytes,
          name: fileName,
          mimeType: ImageCropperConstants.exportedMimeType,
        );
      } else {
        final tempFile = File('${Directory.systemTemp.path}/$fileName');
        await tempFile.writeAsBytes(pngBytes, flush: true);
        if (!mounted) return;
        croppedXFile = XFile(
          tempFile.path,
          name: fileName,
          mimeType: ImageCropperConstants.exportedMimeType,
        );
      }
      Navigator.of(context).pop(croppedXFile);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isExporting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppText.imageProcessFailedMessage),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppHelperFunctions.isDarkMode(context);
    final bgColor = isDark ? AppColors.charcoalBlack : AppColors.white;
    final fgColor = isDark ? AppColors.white : AppColors.textPrimary;
    final canInteract = _uiImage != null && !_isExporting;

    return AppSystemUiOverlay(
      child: Scaffold(
        backgroundColor: bgColor,
        appBar: CropAppBar(
          title: widget.title,
          backgroundColor: bgColor,
          foregroundColor: fgColor,
          isDark: isDark,
          onClose: _isExporting ? null : () => Navigator.of(context).pop(),
          onRotate: canInteract ? _rotateRight : null,
        ),
        body: Column(
          children: [
            Expanded(
              child: SafeArea(
                top: false,
                bottom: false,
                child: CropImageWorkspace(
                  image: _uiImage,
                  loadError: _loadError,
                  isDark: isDark,
                  foregroundColor: fgColor,
                  zoom: _zoom,
                  offset: _offset,
                  quarterTurns: _quarterTurns,
                  computeBaseDisplaySize: _baseDisplaySize,
                  clampOffset: _clampOffset,
                  onCropBoxSizeChanged: (size) => _currentCropBoxSize = size,
                  onScaleStart: _onScaleStart,
                  onScaleUpdate: _onScaleUpdate,
                  onDoubleTap: _onDoubleTap,
                  showGrid: widget.showGrid,
                  showCircleGuide: widget.showCircleGuide,
                ),
              ),
            ),
            CropBottomControls(
              zoom: _zoom,
              minZoom: widget.minZoom,
              maxZoom: widget.maxZoom,
              canInteract: canInteract,
              isBusy: _isExporting,
              isDark: isDark,
              foregroundColor: fgColor,
              onZoomChanged: _onZoomSliderChanged,
              onCancel: () => Navigator.of(context).pop(),
              onReset: _resetTransform,
              onConfirm: _cropAndReturn,
            ),
          ],
        ),
      ),
    );
  }
}
