import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:groom_go/core/theme/app_theme.dart';
import 'package:groom_go/features/booking/screens/booking_detail_screen.dart';
import 'package:groom_go/features/booking/screens/bookings_screen.dart';
import 'package:material_ui/material_ui.dart';

GoRouter _buildRouter() {
  return GoRouter(
    initialLocation: '/bookings',
    routes: [
      GoRoute(path: '/bookings', builder: (_, _) => const BookingsScreen()),
      GoRoute(
        path: '/bookings/:id',
        builder: (_, state) =>
            BookingDetailScreen(bookingId: state.pathParameters['id']!),
      ),
    ],
  );
}

void main() {
  testWidgets('View booking details, status timeline, and cancel with reason',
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

    // Open Signature Full Groom detail page
    await tester.tap(find.text('Signature Full Groom'));
    await tester.pumpAndSettle();

    expect(find.text('Booking Details'), findsOneWidget);
    expect(find.text('Booking Status'), findsOneWidget);
    expect(find.text('Slot Confirmed'), findsOneWidget);

    // Scroll to Cancel Booking and confirm with reason chip
    final listScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Cancel Booking'),
      250,
      scrollable: listScroll,
    );
    await tester.tap(find.text('Cancel Booking'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pet unwell'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm Cancel'));
    await tester.pumpAndSettle();

    // Status updates live to CANCELLED with reason shown
    await tester.scrollUntilVisible(
      find.text('CANCELLED'),
      -300,
      scrollable: listScroll,
    );
    expect(find.text('CANCELLED'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Booking Cancelled'),
      250,
      scrollable: listScroll,
    );
    expect(find.text('Booking Cancelled'), findsOneWidget);
    expect(find.text('Pet unwell'), findsAtLeastNWidgets(1));

    // Return to Bookings and verify Cancelled history tab shows it
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelled'));
    await tester.pumpAndSettle();
    expect(find.text('Signature Full Groom'), findsOneWidget);
    expect(find.text('Tick Treatment'), findsOneWidget);
  });
}
