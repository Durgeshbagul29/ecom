import 'package:carousel_slider/carousel_slider.dart';
import 'package:ecom/common/custom_shapes/containers/circular_container.dart';
import 'package:ecom/common/widgets/images_design/app_rounded_image.dart';
import 'package:ecom/common/widgets/shimmers/shimmer.dart';
import 'package:ecom/features/shop/controllers/banner_controller.dart';
import 'package:ecom/routes/app_routes.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BannerSlider extends StatelessWidget {
  const BannerSlider({
    super.key,
    required this.cHeight,
    this.cWidth,
    this.autoPlay = true,
    this.autoPlaySec,
  });

  final double cHeight;
  final double? cWidth;
  final bool autoPlay;
  final int? autoPlaySec;

  @override
  Widget build(BuildContext context) {
    final controller = BannerController.instance;

    return Obx(() {
      if (controller.isLoading.value) {
        return AppShimmerEffect(
          width: cWidth ?? double.infinity,
          height: cHeight,
          radius: AppSizes.borderRadiusXXl,
        );
      }

      if (controller.banners.isEmpty) {
        return SizedBox(
          width: cWidth ?? double.infinity,
          height: cHeight,
          child: const Center(child: Text('No Banners Found!')),
        );
      }

      return Column(
        children: [
          // Banner Carousel Slider
          SizedBox(
            width: cWidth ?? double.infinity,
            child: CarouselSlider(
              options: CarouselOptions(
                viewportFraction: 1,
                height: cHeight,
                autoPlay: autoPlay && controller.banners.length > 1,
                autoPlayInterval: Duration(seconds: autoPlaySec ?? 3),
                autoPlayAnimationDuration: const Duration(milliseconds: 800),
                autoPlayCurve: Curves.easeInOut,
                onPageChanged: (index, _) => controller.updatePageIndicator(index),
              ),
              items: controller.banners
                  .map(
                    (banner) => AppRoundedImage(
                      imageUrl: banner.imageUrl,
                      isNetworking: banner.imageUrl.startsWith('http'),
                      width: cWidth ?? double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.xs,
                      ),
                      fit: BoxFit.cover,
                      onPressed: banner.targetScreen.isNotEmpty
                          ? () => AppRoutes.openTargetScreen(
                                banner.targetScreen,
                              )
                          : null,
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: AppSizes.spaceBtwItems),

          // Banners Slider Dots Indicator
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (int i = 0; i < controller.banners.length; i++)
                CircularContainer(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(right: 6),
                  backgroundColor: controller.carouselCurrentIndex.value == i
                      ? AppColors.primary
                      : Colors.transparent,
                  shadowBorder: true,
                ),
            ],
          ),
        ],
      );
    });
  }
}
