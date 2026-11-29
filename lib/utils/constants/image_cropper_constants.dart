/// Configuration constants for the reusable square image cropper.
class ImageCropperConstants {
  ImageCropperConstants._();

  static const double minZoom = 1.0;
  static const double maxZoom = 4.0;
  static const double doubleTapZoom = 2.0;
  static const double doubleTapZoomResetThreshold = 1.05;

  static const int maxDecodeDimension = 2560;
  static const int maxExportDimension = 1200;
  static const int fallbackExportDimension = 900;
  static const int maxSafePngBytes = 8 * 1024 * 1024;
  static const int quarterTurnsFullCircle = 4;
  static const int gridDivisions = 3;

  static const double darkScrimAlpha = 0.65;
  static const double lightScrimAlpha = 0.45;
  static const double gridLineAlpha = 0.25;
  static const double circleGuideAlpha = 0.35;
  static const double sliderOverlayAlpha = 0.2;

  static const String exportedFilePrefix = 'profile_picture_';
  static const String exportedFileExtension = '.png';
  static const String exportedMimeType = 'image/png';
}
