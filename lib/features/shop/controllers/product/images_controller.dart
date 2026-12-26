import 'package:cached_network_image/cached_network_image.dart';
import 'package:ecom/common/widgets/appbar/appbar.dart';
import 'package:ecom/common/widgets/profile_image_viewer/widgets/zoomable_image_view.dart';
import 'package:ecom/common/widgets/system_ui/app_system_ui_overlay.dart';
import 'package:ecom/features/shop/controllers/product/variation_controller.dart';
import 'package:ecom/features/shop/models/product_model.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/images.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ImagesController extends GetxController {
  static ImagesController get instance => Get.find();

  // Variables
  RxString selectedProductImage = ''.obs;
  final List<String> productImages = [];

  // Get All Images from product and variations
  List<String> getAllProductImages(ProductModel product) {
    // Use set to add unique images only
    Set<String> images = {};

    // Load thumbnail image
    if (product.thumbnail.isNotEmpty) {
      images.add(product.thumbnail);
    }

    // Get all images from product model if not null
    if (product.images != null) {
      images.addAll(product.images!.where((img) => img.isNotEmpty));
    }

    // Get all images from product variations if not null
    if (product.productVariations != null &&
        product.productVariations!.isNotEmpty) {
      images.addAll(
        product.productVariations!
            .map((variation) => variation.image)
            .where((img) => img.isNotEmpty),
      );
    }

    // Assign selected variation image if available, otherwise first image
    final selectedVariation = Get.isRegistered<VariationController>()
        ? VariationController.instance.selectedVariation.value
        : null;
    if (selectedVariation != null &&
        selectedVariation.id.isNotEmpty &&
        selectedVariation.image.isNotEmpty &&
        images.contains(selectedVariation.image)) {
      selectedProductImage.value = selectedVariation.image;
    } else {
      selectedProductImage.value = images.isNotEmpty ? images.first : '';
    }

    productImages
      ..clear()
      ..addAll(images);

    return productImages.toList();
  }

  /// Shows Images Popup with zoom and left/right swipe navigation.
  void showEnlargedImage(String image, {List<String>? images}) {
    final galleryImages = (images != null && images.isNotEmpty)
        ? images
        : (productImages.isNotEmpty
              ? List<String>.from(productImages)
              : [image]);
    final foundIndex = galleryImages.indexOf(image);
    final initialIndex = foundIndex >= 0 ? foundIndex : 0;

    Get.to(
      fullscreenDialog: true,
      () => _EnlargedProductImageViewer(
        images: galleryImages,
        initialIndex: initialIndex,
        onImageChanged: (img) => selectedProductImage.value = img,
      ),
    );
  }
}

class _EnlargedProductImageViewer extends StatefulWidget {
  const _EnlargedProductImageViewer({
    required this.images,
    required this.initialIndex,
    this.onImageChanged,
  });

  final List<String> images;
  final int initialIndex;
  final ValueChanged<String>? onImageChanged;

  @override
  State<_EnlargedProductImageViewer> createState() =>
      _EnlargedProductImageViewerState();
}

class _EnlargedProductImageViewerState
    extends State<_EnlargedProductImageViewer> {
  late final PageController _pageController;
  late int _currentIndex;
  bool _isZoomed = false;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Widget _buildImage(String image) {
    return Padding(
      padding: const EdgeInsets.all(AppSizes.defaultSpace),
      child: image.startsWith('http')
          ? CachedNetworkImage(
              imageUrl: image,
              fit: BoxFit.contain,
              progressIndicatorBuilder: (_, __, downloadProgress) =>
                  CircularProgressIndicator(
                    value: downloadProgress.progress,
                    color: AppColors.primary,
                  ),
              errorWidget: (_, __, ___) => const Icon(Icons.error),
            )
          : Image.asset(
              image.isEmpty ? AppImages.noProductImage : image,
              fit: BoxFit.contain,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppSystemUiOverlay(
      child: Scaffold(
        appBar: CustomAppBar(
          showBackArrow: true,
          title: widget.images.length > 1
              ? Text(
                  '${_currentIndex + 1} / ${widget.images.length}',
                  style: Theme.of(context).textTheme.titleMedium,
                )
              : null,
          actions: [
            IconButton(
              onPressed: () => Get.back(),
              icon: const Icon(Icons.close),
            ),
          ],
        ),
        body: PageView.builder(
          controller: _pageController,
          itemCount: widget.images.length,
          physics: _isZoomed
              ? const NeverScrollableScrollPhysics()
              : const BouncingScrollPhysics(),
          onPageChanged: (index) {
            setState(() {
              _currentIndex = index;
              _isZoomed = false;
            });
            widget.onImageChanged?.call(widget.images[index]);
          },
          itemBuilder: (_, index) {
            return ZoomableImageView(
              onZoomChanged: (zoomed) {
                if (_isZoomed != zoomed) {
                  setState(() => _isZoomed = zoomed);
                }
              },
              child: _buildImage(widget.images[index]),
            );
          },
        ),
      ),
    );
  }
}
