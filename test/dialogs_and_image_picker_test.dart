import 'package:ecom/common/widgets/dialogs/app_dialog.dart';
import 'package:ecom/common/widgets/image_source_picker/image_source_picker_sheet.dart';
import 'package:ecom/utils/constants/app_text.dart';
import 'package:ecom/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  testWidgets('AppDialog.showDelete triggers confirm and cancel properly',
      (WidgetTester tester) async {
    var confirmed = false;
    var cancelled = false;
    bool? dialogResult;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  dialogResult = await AppDialog.showDelete(
                    context: context,
                    title: AppText.deleteAccountTitle,
                    message: AppText.deleteAccountMessage,
                    onConfirm: () => confirmed = true,
                    onCancel: () => cancelled = true,
                  );
                },
                child: const Text('Open Delete'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Delete'));
    await tester.pumpAndSettle();

    expect(find.text(AppText.deleteAccountTitle), findsOneWidget);
    expect(find.text(AppText.deleteAccountMessage), findsOneWidget);
    expect(find.byIcon(Iconsax.trash), findsOneWidget);
    expect(find.text(AppText.delete), findsOneWidget);
    expect(find.text(AppText.cancel), findsOneWidget);

    await tester.tap(find.text(AppText.cancel));
    await tester.pumpAndSettle();
    expect(cancelled, isTrue);
    expect(confirmed, isFalse);
    expect(dialogResult, isFalse);

    cancelled = false;
    await tester.tap(find.text('Open Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppText.delete));
    await tester.pumpAndSettle();

    expect(confirmed, isTrue);
    expect(cancelled, isFalse);
    expect(dialogResult, isTrue);
  });

  testWidgets('AppDialog renders warning, alert, success, and error variants',
      (WidgetTester tester) async {
    final variants = [
      (
        widget: const AppDialog.warning(
          title: 'Warning Title',
          message: 'Warning Message',
        ),
        icon: Iconsax.warning_2,
        color: AppColors.warning,
      ),
      (
        widget: const AppDialog.alert(
          title: 'Alert Title',
          message: 'Alert Message',
        ),
        icon: Iconsax.info_circle,
        color: AppColors.info,
      ),
      (
        widget: const AppDialog.success(
          title: 'Success Title',
          message: 'Success Message',
        ),
        icon: Iconsax.tick_circle,
        color: AppColors.success,
      ),
      (
        widget: const AppDialog.error(
          title: 'Error Title',
          message: 'Error Message',
        ),
        icon: Iconsax.close_circle,
        color: AppColors.error,
      ),
    ];

    for (final v in variants) {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(),
          home: Scaffold(body: v.widget),
        ),
      );

      final icon = tester.widget<Icon>(find.byIcon(v.icon));
      expect(icon.color, equals(v.color));
      expect(find.text(AppText.ok), findsOneWidget);
    }
  });

  testWidgets('AppDialog respects light and dark theme surface colors',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.light(),
        home: const Scaffold(
          body: AppDialog.alert(title: 'Light', message: 'Body'),
        ),
      ),
    );
    expect(
      tester.widget<Dialog>(find.byType(Dialog)).backgroundColor,
      equals(AppColors.white),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        themeAnimationDuration: Duration.zero,
        home: const Scaffold(
          body: AppDialog.alert(title: 'Dark', message: 'Body'),
        ),
      ),
    );
    await tester.pump();
    expect(
      tester.widget<Dialog>(find.byType(Dialog)).backgroundColor,
      equals(AppColors.cardBlack),
    );
  });

  testWidgets('ImageSourcePickerSheet.show returns selected camera or gallery',
      (WidgetTester tester) async {
    ImageSource? selectedSource;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  selectedSource = await ImageSourcePickerSheet.show(context);
                },
                child: const Text('Pick Photo'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Pick Photo'));
    await tester.pumpAndSettle();

    expect(find.text(AppText.profilePhoto), findsOneWidget);
    expect(find.text(AppText.camera), findsOneWidget);
    expect(find.text(AppText.gallery), findsOneWidget);

    await tester.tap(find.text(AppText.camera));
    await tester.pumpAndSettle();
    expect(selectedSource, equals(ImageSource.camera));

    await tester.tap(find.text('Pick Photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppText.gallery));
    await tester.pumpAndSettle();
    expect(selectedSource, equals(ImageSource.gallery));
  });
}
