import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:groom_go/core/theme/app_theme.dart';
import 'package:groom_go/features/photos/screens/photo_comparison_screen.dart';
import 'package:groom_go/features/photos/screens/photos_gallery_screen.dart';
import 'package:groom_go/features/photos/screens/upload_photo_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

GoRouter _buildRouter() {
  return GoRouter(
    initialLocation: '/photos',
    routes: [
      GoRoute(path: '/photos', builder: (_, _) => const PhotosGalleryScreen()),
      GoRoute(
        path: '/photos/upload',
        builder: (_, _) => const UploadPhotoScreen(),
      ),
      GoRoute(
        path: '/photos/:id',
        builder: (_, state) =>
            PhotoComparisonScreen(photoSetId: state.pathParameters['id']!),
      ),
    ],
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Gallery filters by pet, opens comparison slider & uploads new set',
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

    expect(find.text('Grooming Photos'), findsOneWidget);
    expect(find.textContaining('Sample Photos'), findsOneWidget);
    expect(find.text('Milo'), findsAtLeastNWidgets(1));
    expect(find.text('Luna'), findsAtLeastNWidgets(1));

    // Filter to Milo only
    await tester.tap(find.widgetWithText(ChoiceChip, 'Milo'));
    await tester.pumpAndSettle();
    expect(find.text('1 before & after sets'), findsOneWidget);

    // Open comparison view and toggle Side by Side
    await tester.tap(find.text('Signature Full Groom'));
    await tester.pumpAndSettle();
    expect(find.text('Split Slider'), findsOneWidget);
    expect(find.byType(Slider), findsOneWidget);
    expect(find.text('Linked Records'), findsOneWidget);
    expect(find.text('GG-4821'), findsOneWidget);

    await tester.tap(find.text('Side by Side'));
    await tester.pumpAndSettle();
    expect(find.byType(Slider), findsNothing);

    // Go back and upload a new photo set
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Upload photos'));
    await tester.pumpAndSettle();
    expect(find.text('Upload Grooming Photos'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Oatmeal Spa Bath');
    await tester.enterText(find.byType(TextFormField).at(1), 'Shiny coat!');
    await tester.ensureVisible(find.text('Save to Gallery'));
    await tester.tap(find.text('Save to Gallery'));
    await tester.pumpAndSettle();

    expect(find.text('Oatmeal Spa Bath'), findsOneWidget);
    expect(find.text('Shiny coat!'), findsOneWidget);
  });
}
