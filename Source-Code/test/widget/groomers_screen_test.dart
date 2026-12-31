import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:groom_go/core/theme/app_theme.dart';
import 'package:groom_go/features/groomers/screens/groomer_detail_screen.dart';
import 'package:groom_go/features/groomers/screens/groomers_screen.dart';
import 'package:material_ui/material_ui.dart';

GoRouter _buildRouter() {
  return GoRouter(
    initialLocation: '/groomers',
    routes: [
      GoRoute(path: '/groomers', builder: (_, _) => const GroomersScreen()),
      GoRoute(
        path: '/groomers/:id',
        builder: (_, state) =>
            GroomerDetailScreen(groomerId: state.pathParameters['id']!),
      ),
    ],
  );
}

void main() {
  testWidgets(
      'Groomer profiles show sample disclaimer, details, filter & contact info',
      (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.light,
        routerConfig: _buildRouter(),
      ),
    );
    await tester.pumpAndSettle();

    // Sample data disclosure and groomer card details visible
    expect(find.textContaining('Sample Data'), findsOneWidget);
    expect(find.text('SAMPLE'), findsAtLeastNWidgets(1));
    expect(find.text('Rhea Nair'), findsOneWidget);
    expect(find.text('7 yrs exp'), findsOneWidget);
    expect(find.text('+91 90000 00011'), findsOneWidget);
    expect(find.text('rhea.nair.sample@groomgo.example'), findsOneWidget);

    // Filter to Available Today hides Meera Iyer (tomorrow)
    await tester.tap(find.text('Available Today'));
    await tester.pumpAndSettle();
    expect(find.text('3 sample specialists'), findsOneWidget);
    expect(find.text('Meera Iyer'), findsNothing);

    // Open Rhea Nair detail profile
    await tester.tap(find.text('Rhea Nair'));
    await tester.pumpAndSettle();
    expect(find.text('SAMPLE DATA'), findsOneWidget);
    expect(find.text('7 yrs'), findsOneWidget);
    expect(find.text('1480+'), findsOneWidget);

    final listScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Contact Information'),
      250,
      scrollable: listScroll,
    );
    expect(find.text('rhea.nair.sample@groomgo.example'), findsOneWidget);
  });
}
