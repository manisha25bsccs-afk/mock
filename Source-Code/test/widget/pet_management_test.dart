import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:groom_go/core/theme/app_theme.dart';
import 'package:groom_go/features/pets/screens/my_pets_screen.dart';
import 'package:groom_go/features/pets/screens/pet_form_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

GoRouter _buildPetsRouter() {
  return GoRouter(
    initialLocation: '/pets',
    routes: [
      GoRoute(path: '/pets', builder: (_, _) => const MyPetsScreen()),
      GoRoute(path: '/pets/new', builder: (_, _) => const PetFormScreen()),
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

  testWidgets('Create, filter, edit, and delete pet flows work end-to-end',
      (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final router = _buildPetsRouter();
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Filter to Cats only -> Luna visible, Milo hidden
    await tester.tap(find.text('Cats'));
    await tester.pumpAndSettle();
    expect(find.text('Luna'), findsOneWidget);
    expect(find.text('Milo'), findsNothing);

    // Search for Milo after resetting filter
    await tester.tap(find.text('All (3)'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Milo');
    await tester.pumpAndSettle();
    expect(find.byTooltip('Edit Milo'), findsOneWidget);
    expect(find.text('Rocky'), findsNothing);
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();

    // Create a new pet via /pets/new
    await tester.tap(find.byTooltip('Add pet'));
    await tester.pumpAndSettle();
    expect(find.text('Add Pet'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Simba');
    await tester.enterText(find.byType(TextFormField).at(2), '12.5');
    await tester.ensureVisible(find.text('Save Pet'));
    await tester.tap(find.text('Save Pet'));
    await tester.pumpAndSettle();

    expect(find.text('4 saved profiles'), findsOneWidget);
    expect(find.text('Simba'), findsOneWidget);

    // Edit Simba -> rename to Simba Jr
    await tester.tap(find.byTooltip('Edit Simba'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Pet'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), 'Simba Jr');
    await tester.ensureVisible(find.text('Save Changes'));
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();
    expect(find.text('Simba Jr'), findsOneWidget);

    // Delete Simba Jr via edit screen dialog
    await tester.tap(find.byTooltip('Edit Simba Jr'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete pet'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('3 saved profiles'), findsOneWidget);
    expect(find.text('Simba Jr'), findsNothing);
  });
}
