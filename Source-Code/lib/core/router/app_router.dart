import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/widgets.dart';

import '../../features/booking/screens/booking_confirmation_screen.dart';
import '../../features/booking/screens/booking_detail_screen.dart';
import '../../features/booking/screens/bookings_screen.dart';
import '../../features/design_system/screens/design_system_screen.dart';
import '../../features/groomers/screens/groomer_detail_screen.dart';
import '../../features/groomers/screens/groomers_screen.dart';
import '../../features/history/screens/grooming_history_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/notifications/screens/notifications_screen.dart';
import '../../features/onboarding/screens/login_screen.dart';
import '../../features/onboarding/screens/onboarding_screen.dart';
import '../../features/onboarding/screens/register_screen.dart';
import '../../features/onboarding/screens/splash_screen.dart';
import '../../features/onboarding/screens/welcome_screen.dart';
import '../../features/packages/screens/package_detail_screen.dart';
import '../../features/packages/screens/packages_screen.dart';
import '../../features/pets/screens/my_pets_screen.dart';
import '../../features/pets/screens/pet_detail_screen.dart';
import '../../features/pets/screens/pet_form_screen.dart';
import '../../features/photos/screens/photo_comparison_screen.dart';
import '../../features/photos/screens/photos_gallery_screen.dart';
import '../../features/photos/screens/upload_photo_screen.dart';
import '../../features/profile/screens/about_screen.dart';
import '../../features/profile/screens/addresses_screen.dart';
import '../../features/profile/screens/edit_profile_screen.dart';
import '../../features/profile/screens/help_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/recurring/screens/recurring_schedules_screen.dart';
import '../../features/schedule/screens/schedule_screen.dart';
import '../../features/tracking/screens/arrival_tracking_screen.dart';
import 'main_shell_scaffold.dart';

/// Root GoRouter configuration connecting auth flow and 5-tab shell routes.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    errorBuilder: (context, state) => ResponsiveFrame(
      child: Scaffold(
        appBar: const AppTopBar(title: 'Page Not Found'),
        body: EmptyStateView(
          icon: Icons.explore_off_outlined,
          title: 'We couldn’t find that page',
          message: 'Route "${state.uri}" is unavailable. Return home to continue.',
          actionLabel: 'Go to Home',
          onActionTap: () => context.go('/home'),
        ),
      ),
    ),
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/design-system',
        builder: (context, state) => const DesignSystemScreen(),
      ),
      GoRoute(
        path: '/groomers',
        builder: (context, state) => const GroomersScreen(),
      ),
      GoRoute(
        path: '/groomers/:id',
        builder: (context, state) => GroomerDetailScreen(
          groomerId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/photos',
        builder: (context, state) => PhotosGalleryScreen(
          initialPetId: state.uri.queryParameters['petId'],
        ),
      ),
      GoRoute(
        path: '/photos/upload',
        builder: (context, state) => UploadPhotoScreen(
          initialPetId: state.uri.queryParameters['petId'],
          initialBookingId: state.uri.queryParameters['bookingId'],
        ),
      ),
      GoRoute(
        path: '/photos/:id',
        builder: (context, state) => PhotoComparisonScreen(
          photoSetId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/history',
        builder: (context, state) => GroomingHistoryScreen(
          initialPetId: state.uri.queryParameters['petId'],
        ),
      ),
      GoRoute(
        path: '/recurring',
        builder: (context, state) => RecurringSchedulesScreen(
          initialPetId: state.uri.queryParameters['petId'],
        ),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/profile/edit',
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/profile/addresses',
        builder: (context, state) => const AddressesScreen(),
      ),
      GoRoute(
        path: '/profile/help',
        builder: (context, state) => const HelpScreen(),
      ),
      GoRoute(
        path: '/profile/about',
        builder: (context, state) => const AboutScreen(),
      ),
      GoRoute(
        path: '/packages',
        builder: (context, state) => const PackagesScreen(),
      ),
      GoRoute(
        path: '/packages/:id',
        builder: (context, state) => PackageDetailScreen(
          packageId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/bookings/:id/confirmation',
        builder: (context, state) => BookingConfirmationScreen(
          bookingId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/bookings/:id',
        builder: (context, state) => BookingDetailScreen(
          bookingId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/bookings/:id/track',
        builder: (context, state) => ArrivalTrackingScreen(
          bookingId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/pets/new',
        builder: (context, state) => const PetFormScreen(),
      ),
      GoRoute(
        path: '/pets/:id',
        builder: (context, state) => PetDetailScreen(
          petId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/pets/:id/edit',
        builder: (context, state) => PetFormScreen(
          petId: state.pathParameters['id'],
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShellScaffold(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/bookings',
                builder: (context, state) => const BookingsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/pets',
                builder: (context, state) => const MyPetsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/schedule',
                builder: (context, state) => ScheduleScreen(
                  initialPackageId: state.uri.queryParameters['packageId'],
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
