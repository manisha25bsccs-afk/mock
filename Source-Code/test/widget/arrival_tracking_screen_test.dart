import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:groom_go/core/theme/app_theme.dart';
import 'package:groom_go/features/tracking/screens/arrival_tracking_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
      'Arrival tracking clearly labels simulation and updates stage & timeline',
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
          home: const ArrivalTrackingScreen(bookingId: 'bk-1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Clear simulation labels visible
    expect(find.textContaining('Simulated Tracking'), findsOneWidget);
    expect(find.text('SIMULATION MODE'), findsOneWidget);
    expect(find.text('SIMULATED GPS'), findsOneWidget);
    expect(find.text('ETA 14 min'), findsOneWidget);

    // Advance stage via Next Stage button
    final listScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Next Stage'),
      250,
      scrollable: listScroll,
    );
    await tester.tap(find.text('Next Stage'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('ETA 4 min'),
      -250,
      scrollable: listScroll,
    );
    expect(find.text('ETA 4 min'), findsOneWidget);

    // Scroll to timeline and jump to Arrived
    await tester.scrollUntilVisible(
      find.text('Arrival Status Timeline'),
      300,
      scrollable: listScroll,
    );
    await tester.drag(listScroll, const Offset(0, -400));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Arrived').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Arrived').last);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Groomer Arrived'),
      -300,
      scrollable: listScroll,
    );
    expect(find.text('Groomer Arrived'), findsOneWidget);
  });
}
