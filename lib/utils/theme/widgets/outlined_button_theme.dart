import 'package:ecom/utils/theme/theme.dart';
import 'package:ecom/utils/theme/widgets/text_theme.dart';
import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import '../../constants/sizes.dart';

class AppOutlinedButtonTheme{

  AppOutlinedButtonTheme._();

  static final lightOutlinedButtonTheme  = OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      elevation: 0,
      foregroundColor: AppColors.dark,
      side: const BorderSide(color: AppColors.borderPrimary),
      textStyle: AppTextTheme.lightTextTheme.titleLarge?.copyWith(
        fontFamily: AppTheme.fontFamily,
        color: AppColors.black,
      ),
      padding: const EdgeInsets.symmetric(vertical: AppSizes.buttonHeight, horizontal: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.buttonRadius)),
    ),
  );


  static final darkOutlinedButtonTheme = OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.light,
      side: const BorderSide(color: AppColors.borderPrimary),
      textStyle: AppTextTheme.darkTextTheme.titleLarge?.copyWith(
        fontFamily: AppTheme.fontFamily,
        color: AppColors.textWhite,
      ),
      padding: const EdgeInsets.symmetric(vertical: AppSizes.buttonHeight, horizontal: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSizes.buttonRadius)),
    ),
  );
}
