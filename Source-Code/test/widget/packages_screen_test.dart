import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:groom_go/core/theme/app_theme.dart';
import 'package:groom_go/features/packages/screens/package_detail_screen.dart';
import 'package:groom_go/features/packages/screens/packages_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

GoRouter _buildRouter() {
  return GoRouter(
    initialLocation: '/packages',
    routes: [
      GoRoute(path: '/packages', builder: (_, _) => const PackagesScreen()),
      GoRoute(
        path: '/packages/:id',
        builder: (_, state) =>
            PackageDetailScreen(packageId: state.pathParameters['id']!),
      ),
    ],
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Packages screen displays all 5 packages, updates size price & edits price',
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
    expect(find.text('Basic Bath'), findsOneWidget);
    expect(find.text('₹499'), findsOneWidget);
    expect(find.text('Full Grooming'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Premium Spa'),
      300,
      scrollable: listScroll,
    );
    expect(find.text('Nail Care'), findsOneWidget);
    expect(find.text('Tick Treatment'), findsOneWidget);
    expect(find.text('Premium Spa'), findsOneWidget);

    // Scroll back up and switch to Large (+₹400)
    await tester.scrollUntilVisible(
      find.text('Large (+₹400)'),
      -300,
      scrollable: listScroll,
    );
    await tester.tap(find.text('Large (+₹400)'));
    await tester.pumpAndSettle();
    expect(find.text('₹899'), findsOneWidget); // Basic Bath 499 + 400

    // Open Basic Bath details and verify configurable pricing table
    await tester.tap(find.text('Basic Bath'));
    await tester.pumpAndSettle();
    expect(find.text('About this Package'), findsOneWidget);
    expect(find.text('Configurable Pricing'), findsOneWidget);

    // Edit base price to 600
    await tester.tap(find.byTooltip('Configure price'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), '600');
    await tester.ensureVisible(find.text('Save Configuration'));
    await tester.tap(find.text('Save Configuration'));
    await tester.pumpAndSettle();

    // Large price should now be 600 + 400 = 1000
    expect(find.text('₹1000'), findsAtLeastNWidgets(1));
  });
}
