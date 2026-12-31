import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:groom_go/core/theme/app_theme.dart';
import 'package:groom_go/features/home/screens/home_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
      'Home Dashboard displays welcome, promos, quick actions, pets, categories and bookings',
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
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final listScroll = find.byType(Scrollable).first;

    expect(find.text('Hello, Guest'), findsOneWidget);
    expect(find.text('Promotions & Offers'), findsOneWidget);
    expect(find.text('CODE: PAW20'), findsOneWidget);
    expect(find.text('Quick Actions'), findsOneWidget);
    expect(find.text('Book Now'), findsOneWidget);
    expect(find.text('Add Pet'), findsAtLeastNWidgets(1));

    // Scroll to pets & categories
    await tester.scrollUntilVisible(
      find.text('Milo'),
      250,
      scrollable: listScroll,
    );
    expect(find.text('Milo'), findsAtLeastNWidgets(1));
    expect(find.text('Luna'), findsAtLeastNWidgets(1));

    await tester.scrollUntilVisible(
      find.text('Bath & Brush'),
      250,
      scrollable: listScroll,
    );
    expect(find.text('Grooming Categories'), findsOneWidget);
    expect(find.text('Bath & Brush'), findsOneWidget);
    expect(find.text('Full Groom'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Upcoming Bookings'),
      250,
      scrollable: listScroll,
    );
    await tester.scrollUntilVisible(
      find.text('Gentle Coat Brush & Nail Trim'),
      250,
      scrollable: listScroll,
    );
    expect(find.text('Signature Full Groom'), findsOneWidget);
    expect(find.text('Gentle Coat Brush & Nail Trim'), findsOneWidget);

    // Scroll to Featured Groomers section
    await tester.scrollUntilVisible(
      find.text('Featured Groomers'),
      250,
      scrollable: listScroll,
    );
    expect(find.text('Featured Groomers'), findsOneWidget);
    expect(find.text('Rhea Nair'), findsOneWidget);

    // Scroll back up to category strip and filter by Nail Trim
    await tester.scrollUntilVisible(
      find.text('Nail Trim'),
      -250,
      scrollable: listScroll,
    );
    await tester.ensureVisible(find.text('Nail Trim'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nail Trim'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Gentle Coat Brush & Nail Trim'),
      250,
      scrollable: listScroll,
    );
    expect(find.text('Signature Full Groom'), findsNothing);
    expect(find.text('Gentle Coat Brush & Nail Trim'), findsOneWidget);
  });

  testWidgets('Adding a pet via bottom sheet appends it to My Pets',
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
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final listScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('+ Add'),
      200,
      scrollable: listScroll,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('+ Add'));
    await tester.pumpAndSettle();

    expect(find.text('Add a Pet'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), 'Coco');
    await tester.enterText(find.byType(TextFormField).at(1), 'Shih Tzu');
    await tester.ensureVisible(find.text('Save Pet'));
    await tester.tap(find.text('Save Pet'));
    await tester.pumpAndSettle();

    expect(find.text('4 profiles saved'), findsOneWidget);
    expect(find.text('Coco'), findsOneWidget);
  });
}
