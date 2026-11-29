import 'package:ecom/common/widgets/system_ui/app_system_ui_overlay.dart';
import 'package:ecom/ecom_app.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  tearDown(() {
    Get.reset();
  });

  test('AppSystemUiOverlay.getOverlayStyle configures edge-to-edge light and dark styles', () {
    final lightStyle = AppSystemUiOverlay.getOverlayStyle(isDark: false);
    expect(lightStyle.statusBarColor, Colors.transparent);
    expect(lightStyle.statusBarIconBrightness, Brightness.dark);
    expect(lightStyle.statusBarBrightness, Brightness.light);
    expect(lightStyle.systemStatusBarContrastEnforced, isFalse);
    expect(lightStyle.systemNavigationBarColor, Colors.transparent);
    expect(lightStyle.systemNavigationBarIconBrightness, Brightness.dark);
    expect(lightStyle.systemNavigationBarDividerColor, Colors.transparent);
    expect(lightStyle.systemNavigationBarContrastEnforced, isFalse);

    final darkStyle = AppSystemUiOverlay.getOverlayStyle(isDark: true);
    expect(darkStyle.statusBarColor, Colors.transparent);
    expect(darkStyle.statusBarIconBrightness, Brightness.light);
    expect(darkStyle.statusBarBrightness, Brightness.dark);
    expect(darkStyle.systemStatusBarContrastEnforced, isFalse);
    expect(darkStyle.systemNavigationBarColor, Colors.transparent);
    expect(darkStyle.systemNavigationBarIconBrightness, Brightness.light);
    expect(darkStyle.systemNavigationBarDividerColor, Colors.transparent);
    expect(darkStyle.systemNavigationBarContrastEnforced, isFalse);
  });

  testWidgets('EComApp syncs startup splash scaffold, SafeArea, and SystemUiOverlayStyle on theme change',
      (WidgetTester tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await tester.pumpWidget(const EComApp());
    await tester.pump();

    final lightScaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(lightScaffold.backgroundColor, AppColors.white);
    expect(find.byType(SafeArea), findsOneWidget);

    final lightRegion = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
      find.byType(AnnotatedRegion<SystemUiOverlayStyle>).last,
    );
    expect(lightRegion.value.statusBarIconBrightness, Brightness.dark);
    expect(lightRegion.value.systemNavigationBarIconBrightness, Brightness.dark);

    // Simulate OS switching to Dark Mode
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final darkScaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(darkScaffold.backgroundColor, AppColors.charcoalBlack);

    final darkRegion = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
      find.byType(AnnotatedRegion<SystemUiOverlayStyle>).last,
    );
    expect(darkRegion.value.statusBarIconBrightness, Brightness.light);
    expect(darkRegion.value.systemNavigationBarIconBrightness, Brightness.light);
  });
}
