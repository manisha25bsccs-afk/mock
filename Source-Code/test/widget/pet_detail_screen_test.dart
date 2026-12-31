import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:groom_go/core/theme/app_theme.dart';
import 'package:groom_go/features/pets/screens/my_pets_screen.dart';
import 'package:groom_go/features/pets/screens/pet_detail_screen.dart';
import 'package:groom_go/features/pets/screens/pet_form_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

GoRouter _buildRouter() {
  return GoRouter(
    initialLocation: '/pets',
    routes: [
      GoRoute(path: '/pets', builder: (_, _) => const MyPetsScreen()),
      GoRoute(
        path: '/pets/:id',
        builder: (_, state) =>
            PetDetailScreen(petId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/pets/:id/edit',
        builder: (_, state) => PetFormScreen(petId: state.pathParameters['id']),
      ),
    ],
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Pet detail screen shows preferences, allergies, instructions and history',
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

    // Navigate from My Pets to Milo's detail profile
    await tester.tap(find.text('Milo'));
    await tester.pumpAndSettle();

    expect(find.text('Grooming Preferences'), findsOneWidget);
    expect(find.text('Feather trim'), findsOneWidget);
    expect(find.text('Allergies & Sensitivities'), findsOneWidget);
    expect(find.text('Sulfates'), findsOneWidget);

    // Add a new grooming preference via suggestion chip
    await tester.tap(find.text('+ Add').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Low-noise dryer'));
    await tester.pumpAndSettle();
    expect(find.text('Low-noise dryer'), findsOneWidget);

    // Scroll to Special Instructions
    final listScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Special Instructions'),
      250,
      scrollable: listScroll,
    );
    expect(find.text('Special Instructions'), findsOneWidget);

    // Scroll to Grooming History and log a new visit
    await tester.scrollUntilVisible(
      find.text('+ Log Visit'),
      250,
      scrollable: listScroll,
    );
    await tester.tap(find.text('+ Log Visit'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Oatmeal Spa Bath');
    await tester.ensureVisible(find.text('Add to History'));
    await tester.tap(find.text('Add to History'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Oatmeal Spa Bath'),
      200,
      scrollable: listScroll,
    );
    expect(find.text('Oatmeal Spa Bath'), findsOneWidget);
    expect(find.text('Book Groom for Milo'), findsOneWidget);
  });
}
