import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:groom_go/core/theme/app_theme.dart';
import 'package:groom_go/features/notifications/screens/notifications_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
      'Notifications screen filters categories, marks all read & opens settings',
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
          home: const NotificationsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('2 unread'), findsOneWidget);
    expect(find.text('Upcoming Appointment Reminder'), findsOneWidget);
    expect(find.text('Booking Confirmed'), findsOneWidget);
    expect(find.text('Recurring Grooming Reminder'), findsOneWidget);

    // Filter to Recurring only
    final recurringChip = find.widgetWithText(ChoiceChip, 'Recurring');
    await tester.ensureVisible(recurringChip);
    await tester.pumpAndSettle();
    await tester.tap(recurringChip);
    await tester.pumpAndSettle();
    expect(find.text('Recurring Grooming Reminder'), findsOneWidget);
    expect(find.text('Booking Confirmed'), findsNothing);

    // Reset filter and mark all read
    final allChip = find.widgetWithText(ChoiceChip, 'All (3)');
    await tester.ensureVisible(allChip);
    await tester.pumpAndSettle();
    await tester.tap(allChip);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Mark all read'));
    await tester.pumpAndSettle();
    expect(find.text('All caught up'), findsOneWidget);

    // Open preferences sheet and send a test reminder
    await tester.tap(find.byTooltip('Notification settings'));
    await tester.pumpAndSettle();
    expect(find.text('Notification Preferences'), findsOneWidget);
    expect(find.text('Upcoming Appointments'), findsOneWidget);
    expect(find.text('Booking Confirmations'), findsOneWidget);
    expect(find.text('Recurring Schedules'), findsOneWidget);
    await tester.tap(find.widgetWithText(ActionChip, 'Appointments'));
    await tester.pumpAndSettle();

    expect(find.text('1 unread'), findsOneWidget);
    expect(find.text('Test Appointment Reminder'), findsOneWidget);
  });
}
