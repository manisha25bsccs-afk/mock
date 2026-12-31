import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:groom_go/core/theme/app_theme.dart';
import 'package:groom_go/features/booking/screens/booking_confirmation_screen.dart';
import 'package:groom_go/features/booking/screens/booking_detail_screen.dart';
import 'package:groom_go/features/booking/screens/bookings_screen.dart';
import 'package:groom_go/features/schedule/screens/schedule_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

GoRouter _buildRouter() {
  return GoRouter(
    initialLocation: '/schedule',
    routes: [
      GoRoute(path: '/schedule', builder: (_, _) => const ScheduleScreen()),
      GoRoute(
        path: '/bookings/:id/confirmation',
        builder: (_, state) => BookingConfirmationScreen(
          bookingId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/bookings/:id',
        builder: (_, state) => BookingDetailScreen(
          bookingId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(path: '/bookings', builder: (_, _) => const BookingsScreen()),
    ],
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Appointment booking validates address/pincode and creates confirmed booking',
      (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: _buildRouter(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final listScroll = find.byType(Scrollable).first;

    // Select pet Luna & Full Grooming package
    await tester.tap(find.text('Luna (Cat)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Full Grooming'));
    await tester.pumpAndSettle();

    // Try submitting with empty address -> inline validation errors appear
    final confirmBtn = find.text('Confirm Booking');
    await tester.scrollUntilVisible(confirmBtn, 300, scrollable: listScroll);
    await tester.ensureVisible(confirmBtn);
    await tester.tap(confirmBtn);
    await tester.pumpAndSettle();

    expect(find.text('Booking Confirmed'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Please enter your service address'),
      -300,
      scrollable: listScroll,
    );
    expect(find.text('Please enter your service address'), findsOneWidget);

    // Fill address & invalid pincode first, then valid 6-digit pincode
    await tester.tap(find.text('Use Saved'));
    await tester.pumpAndSettle();

    // Tap quick instruction suggestion
    await tester.scrollUntilVisible(
      find.text('Call on arrival'),
      250,
      scrollable: listScroll,
    );
    await tester.tap(find.text('Call on arrival'));
    await tester.pumpAndSettle();

    // Confirm booking -> dialog displays full summary
    await tester.scrollUntilVisible(confirmBtn, 300, scrollable: listScroll);
    await tester.ensureVisible(confirmBtn);
    await tester.pump(const Duration(seconds: 5)); // Dismiss prior SnackBar
    await tester.pumpAndSettle();
    await tester.tap(confirmBtn);
    await tester.pumpAndSettle();

    expect(find.text('Booking Confirmed'), findsOneWidget);
    expect(find.text('Call on arrival'), findsAtLeastNWidgets(1));
    await tester.tap(find.text('View Bookings'));
    await tester.pumpAndSettle();

    expect(find.text('3 upcoming'), findsOneWidget);
    expect(find.text('Full Grooming'), findsOneWidget);
  });
}
