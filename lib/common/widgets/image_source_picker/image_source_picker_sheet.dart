import 'package:ecom/common/widgets/image_source_picker/widgets/image_source_option.dart';
import 'package:ecom/utils/constants/app_text.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

/// Reusable modal bottom-sheet content for choosing an [ImageSource]
/// (Camera or Gallery).
class ImageSourcePickerSheet extends StatelessWidget {
  const ImageSourcePickerSheet({
    super.key,
    this.title = AppText.profilePhoto,
    this.cameraLabel = AppText.camera,
    this.galleryLabel = AppText.gallery,
    this.showCamera = true,
    this.showGallery = true,
    this.onSourceSelected,
  });

  final String title;
  final String cameraLabel;
  final String galleryLabel;
  final bool showCamera;
  final bool showGallery;
  final ValueChanged<ImageSource>? onSourceSelected;

  /// Opens [ImageSourcePickerSheet] in a modal bottom sheet and returns the
  /// selected [ImageSource], or `null` if dismissed.
  static Future<ImageSource?> show(
    BuildContext? context, {
    String title = AppText.profilePhoto,
    String cameraLabel = AppText.camera,
    String galleryLabel = AppText.gallery,
    bool showCamera = true,
    bool showGallery = true,
  }) {
    final targetContext = context ?? Get.context;
    if (targetContext == null) return Future<ImageSource?>.value(null);

    return showModalBottomSheet<ImageSource>(
      context: targetContext,
      builder: (sheetContext) => ImageSourcePickerSheet(
        title: title,
        cameraLabel: cameraLabel,
        galleryLabel: galleryLabel,
        showCamera: showCamera,
        showGallery: showGallery,
        onSourceSelected: (source) => Navigator.of(sheetContext).pop(source),
      ),
    );
  }

  void _handleSelection(BuildContext context, ImageSource source) {
    if (onSourceSelected != null) {
      onSourceSelected!(source);
    } else {
      Navigator.of(context).pop(source);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.defaultSpace,
          AppSizes.sm,
          AppSizes.defaultSpace,
          AppSizes.defaultSpace,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSizes.spaceBtwItems),
            Row(
              children: [
                if (showCamera)
                  ImageSourceOption(
                    icon: Icons.photo_camera_outlined,
                    label: cameraLabel,
                    onTap: () => _handleSelection(context, ImageSource.camera),
                  ),
                if (showCamera && showGallery)
                  const SizedBox(width: AppSizes.spaceBtwSections),
                if (showGallery)
                  ImageSourceOption(
                    icon: Icons.photo_library_outlined,
                    label: galleryLabel,
                    onTap: () => _handleSelection(context, ImageSource.gallery),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
