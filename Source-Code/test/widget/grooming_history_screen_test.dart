import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:groom_go/core/theme/app_theme.dart';
import 'package:groom_go/features/history/screens/grooming_history_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
      'Grooming history displays dates, packages, pet details, notes & photos',
      (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          home: const GroomingHistoryScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Grooming History'), findsOneWidget);
    expect(find.text('Signature Full Groom'), findsOneWidget);
    expect(find.text('Dec 10, 2026'), findsOneWidget);
    expect(find.text('BEFORE'), findsAtLeastNWidgets(1));
    expect(find.text('AFTER'), findsAtLeastNWidgets(1));
    expect(find.text('Compare Photos'), findsAtLeastNWidgets(1));

    // Filter to "With Photos" shows only records with attached before/after sets
    await tester.tap(find.widgetWithText(FilterChip, 'With Photos'));
    await tester.pumpAndSettle();
    expect(find.text('2 recorded visits'), findsOneWidget);

    // Log a new visit directly from History
    await tester.tap(find.widgetWithText(FilterChip, 'With Photos'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Log visit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Premium Spa');
    await tester.ensureVisible(find.text('Save Visit'));
    await tester.tap(find.text('Save Visit'));
    await tester.pumpAndSettle();

    expect(find.text('5 recorded visits'), findsOneWidget);
  });
}
