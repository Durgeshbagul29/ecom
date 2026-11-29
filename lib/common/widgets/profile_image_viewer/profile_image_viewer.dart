import 'package:ecom/common/widgets/profile_image_viewer/widgets/image_viewer_header.dart';
import 'package:ecom/common/widgets/profile_image_viewer/widgets/viewer_image_content.dart';
import 'package:ecom/common/widgets/profile_image_viewer/widgets/zoomable_image_view.dart';
import 'package:ecom/common/widgets/system_ui/app_system_ui_overlay.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:ecom/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';

/// Full-screen theme-aware image viewer with pinch/double-tap zoom and close header.
class ProfileImageViewer extends StatelessWidget {
  const ProfileImageViewer({
    super.key,
    required this.imageUrl,
    required this.userName,
    this.isNetwork = false,
  });

  final String imageUrl;
  final String userName;
  final bool isNetwork;

  static void show(
    BuildContext context, {
    required String imageUrl,
    required String userName,
    bool isNetwork = false,
  }) {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        pageBuilder: (_, __, ___) => ProfileImageViewer(
          imageUrl: imageUrl,
          userName: userName,
          isNetwork: isNetwork,
        ),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 250),
        reverseTransitionDuration: const Duration(milliseconds: 200),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppHelperFunctions.isDarkMode(context);
    final bgColor = isDark ? AppColors.charcoalBlack : AppColors.white;
    final fgColor = isDark ? AppColors.white : AppColors.textPrimary;

    return AppSystemUiOverlay(
      child: Scaffold(
        backgroundColor: bgColor,
        body: Stack(
          children: [
            // InteractiveViewer spans the full screen so pinch/double-tap zoom
            // expands across the entire viewport rather than clipping to a square.
            Positioned.fill(
              child: ZoomableImageView(
                child: ViewerImageContent(
                  imageUrl: imageUrl,
                  isNetwork: isNetwork,
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: ImageViewerHeader(
                title: userName,
                backgroundColor: bgColor,
                foregroundColor: fgColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
