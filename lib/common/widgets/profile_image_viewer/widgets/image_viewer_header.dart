import 'package:ecom/utils/constants/sizes.dart';
import 'package:flutter/material.dart';

/// Top overlay header with a title, close button, and top-down fade gradient.
class ImageViewerHeader extends StatelessWidget {
  const ImageViewerHeader({
    super.key,
    required this.title,
    required this.backgroundColor,
    required this.foregroundColor,
    this.onClose,
  });

  final String title;
  final Color backgroundColor;
  final Color foregroundColor;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            backgroundColor.withValues(alpha: 0.9),
            backgroundColor.withValues(alpha: 0),
          ],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.sm,
            vertical: AppSizes.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge!
                      .apply(color: foregroundColor),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                onPressed: onClose ?? () => Navigator.of(context).pop(),
                icon: Icon(
                  Icons.close,
                  color: foregroundColor,
                  size: AppSizes.iconMd,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
