import 'package:ecom/common/widgets/system_ui/app_system_ui_overlay.dart';
import 'package:ecom/utils/constants/app_text.dart';
import 'package:ecom/utils/constants/sizes.dart';
import 'package:ecom/utils/theme/widgets/appbar_theme.dart';
import 'package:flutter/material.dart';

/// Top bar for image cropper screens with close, title, and optional rotate action.
class CropAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CropAppBar({
    super.key,
    this.title = AppText.moveAndScale,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.isDark,
    this.onClose,
    this.onRotate,
    this.closeTooltip = AppText.cancel,
    this.rotateTooltip = AppText.rotate90,
    this.showRotateAction = true,
  });

  final String title;
  final Color backgroundColor;
  final Color foregroundColor;
  final bool isDark;
  final VoidCallback? onClose;
  final VoidCallback? onRotate;
  final String closeTooltip;
  final String rotateTooltip;
  final bool showRotateAction;

  @override
  Widget build(BuildContext context) {
    final fallbackAppBarTheme = isDark
        ? AppAppBarTheme.darkAppBarTheme
        : AppAppBarTheme.lightAppBarTheme;
    final appBarTheme = Theme.of(context).appBarTheme;
    final iconSize = appBarTheme.iconTheme?.size ??
        fallbackAppBarTheme.iconTheme?.size ??
        AppSizes.iconMd;
    final titleStyle =
        Theme.of(context).textTheme.headlineSmall?.copyWith(color: foregroundColor);

    return AppBar(
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      elevation: appBarTheme.elevation ?? fallbackAppBarTheme.elevation,
      scrolledUnderElevation: appBarTheme.scrolledUnderElevation ??
          fallbackAppBarTheme.scrolledUnderElevation,
      surfaceTintColor:
          appBarTheme.surfaceTintColor ?? fallbackAppBarTheme.surfaceTintColor,
      systemOverlayStyle: AppSystemUiOverlay.getOverlayStyle(isDark: isDark),
      leading: IconButton(
        onPressed: onClose,
        icon: Icon(Icons.close, color: foregroundColor, size: iconSize),
        tooltip: closeTooltip,
      ),
      title: Text(title, style: titleStyle),
      actions: [
        if (showRotateAction)
          IconButton(
            onPressed: onRotate,
            icon: Icon(Icons.rotate_right, color: foregroundColor, size: iconSize),
            tooltip: rotateTooltip,
          ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(AppSizes.appBarHeight);
}
