import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:groom_go/core/theme/app_theme.dart';
import 'package:groom_go/features/recurring/screens/recurring_schedules_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
      'Recurring schedules shows reminder, breed recommendations, toggles & adds plan',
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
          home: const RecurringSchedulesScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Recurring Schedules'), findsOneWidget);
    expect(find.text('NEXT REMINDER'), findsOneWidget);
    expect(find.text('Breed Recommendations'), findsOneWidget);
    expect(find.textContaining('Long Double Coat'), findsOneWidget);

    // Apply Milo's breed recommendation to open prefilled editor sheet
    await tester.tap(find.text('Apply Plan').first);
    await tester.pumpAndSettle();
    expect(find.text('Create Recurring Schedule'), findsOneWidget);

    await tester.ensureVisible(find.text('Save Plan'));
    await tester.tap(find.text('Save Plan'));
    await tester.pumpAndSettle();

    expect(find.text('3 active plans'), findsOneWidget);
  });
}
