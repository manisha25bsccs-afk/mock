import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:groom_go/core/theme/app_theme.dart';
import 'package:groom_go/core/theme/theme_provider.dart';
import 'package:groom_go/features/profile/screens/about_screen.dart';
import 'package:groom_go/features/profile/screens/addresses_screen.dart';
import 'package:groom_go/features/profile/screens/edit_profile_screen.dart';
import 'package:groom_go/features/profile/screens/help_screen.dart';
import 'package:groom_go/features/profile/screens/profile_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

GoRouter _buildRouter() {
  return GoRouter(
    initialLocation: '/profile',
    routes: [
      GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
      GoRoute(
        path: '/profile/edit',
        builder: (_, _) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/profile/addresses',
        builder: (_, _) => const AddressesScreen(),
      ),
      GoRoute(path: '/profile/help', builder: (_, _) => const HelpScreen()),
      GoRoute(path: '/profile/about', builder: (_, _) => const AboutScreen()),
    ],
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Profile switches theme and opens Edit Profile, Addresses, Help & About',
      (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final router = _buildRouter();
    await tester.pumpWidget(
      ProviderScope(
        child: Consumer(
          builder: (context, ref, _) => MaterialApp.router(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: ref.watch(themeModeProvider),
            routerConfig: router,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Switch theme to Dark
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    // Edit Profile
    await tester.tap(find.text('Edit Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Save Changes'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Manisha');
    await tester.ensureVisible(find.text('Save Changes'));
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();
    expect(find.text('Manisha'), findsOneWidget);

    // Saved Addresses
    await tester.tap(find.text('Saved Addresses'));
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    // Help & Support
    final listScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Help & Support'),
      250,
      scrollable: listScroll,
    );
    await tester.ensureVisible(find.text('Help & Support'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Help & Support'));
    await tester.pumpAndSettle();
    expect(find.text('Frequently Asked Questions'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    // About GroomGo
    await tester.scrollUntilVisible(
      find.text('About GroomGo'),
      250,
      scrollable: listScroll,
    );
    await tester.ensureVisible(find.text('About GroomGo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('About GroomGo'));
    await tester.pumpAndSettle();
    expect(find.text('Version 1.0.0'), findsOneWidget);
  });
}
