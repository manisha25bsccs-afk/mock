import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:groom_go/core/theme/app_theme.dart';
import 'package:groom_go/features/booking/screens/booking_confirmation_screen.dart';
import 'package:groom_go/features/booking/screens/booking_detail_screen.dart';
import 'package:groom_go/features/booking/screens/bookings_screen.dart';
import 'package:groom_go/features/home/screens/home_screen.dart';
import 'package:groom_go/features/pets/screens/my_pets_screen.dart';
import 'package:groom_go/features/profile/screens/profile_screen.dart';
import 'package:groom_go/features/schedule/screens/schedule_screen.dart';
import 'package:groom_go/core/router/main_shell_scaffold.dart';
import 'package:material_ui/material_ui.dart';

GoRouter _buildTestRouter() {
  return GoRouter(
    initialLocation: '/home',
    routes: [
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
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) =>
            MainShellScaffold(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/bookings',
                builder: (_, _) => const BookingsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/pets', builder: (_, _) => const MyPetsScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/schedule',
                builder: (_, _) => const ScheduleScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (_, _) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

void main() {
  testWidgets('All 5 bottom nav tabs navigate cleanly and preserve state',
      (tester) async {
    final router = _buildTestRouter();
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Home tab active
    expect(find.text('Hello, Guest'), findsOneWidget);

    // Tab 1: Bookings
    await tester.tap(find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Bookings'),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Signature Full Groom'), findsOneWidget);
    await tester.tap(find.text('Completed'));
    await tester.pumpAndSettle();
    expect(find.text('Warm Oatmeal Bath & Brush'), findsOneWidget);

    // Tab 2: My Pets
    await tester.tap(find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('My Pets'),
    ));
    await tester.pumpAndSettle();
    expect(find.text('3 saved profiles'), findsOneWidget);
    expect(find.text('Rocky'), findsOneWidget);

    // Tab 3: Schedule
    await tester.tap(find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Schedule'),
    ));
    await tester.pumpAndSettle();
    expect(find.text('1. Select Pet'), findsOneWidget);

    // Fill saved address so validation passes
    final scheduleScroll = find
        .descendant(
          of: find.byType(ScheduleScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    final useSavedBtn = find.text('Use Saved');
    await tester.scrollUntilVisible(
      useSavedBtn,
      300,
      scrollable: scheduleScroll,
    );
    await tester.ensureVisible(useSavedBtn);
    await tester.pumpAndSettle();
    await tester.tap(useSavedBtn);
    await tester.pumpAndSettle();

    // Confirm a new booking on Schedule -> dialog -> View Bookings
    final confirmBtn = find.text('Confirm Booking');
    await tester.scrollUntilVisible(
      confirmBtn,
      300,
      scrollable: scheduleScroll,
    );
    await tester.ensureVisible(confirmBtn);
    await tester.pumpAndSettle();
    await tester.tap(confirmBtn);
    await tester.pumpAndSettle();
    expect(find.text('Booking Confirmed'), findsOneWidget);
    final viewBookingsBtn = find.text('View Bookings');
    await tester.scrollUntilVisible(
      viewBookingsBtn,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(viewBookingsBtn);
    await tester.pumpAndSettle();
    expect(find.text('3 upcoming'), findsOneWidget);

    // Tab 4: Profile
    await tester.tap(find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Profile'),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Profile & Settings'), findsOneWidget);
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Saved Addresses'), findsOneWidget);
  });
}
