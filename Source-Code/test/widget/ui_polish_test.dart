import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:groom_go/core/theme/app_theme.dart';
import 'package:groom_go/core/widgets/widgets.dart';
import 'package:groom_go/features/home/screens/home_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('ErrorStateView, AppLoadingIndicator, AppSkeletonCard & FadeSlideIn render cleanly',
      (tester) async {
    var retried = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: ListView(
            children: [
              FadeSlideIn(
                child: ErrorStateView(
                  title: 'Connection Error',
                  message: 'Could not refresh bookings.',
                  onRetry: () => retried = true,
                ),
              ),
              const AppLoadingIndicator(message: 'Loading pets...'),
              const AppSkeletonCard(),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Connection Error'), findsOneWidget);
    expect(find.text('Loading pets...'), findsOneWidget);
    await tester.tap(find.text('Try Again'));
    expect(retried, isTrue);
  });

  testWidgets('HomeScreen renders cleanly on narrow 360x800 phone viewport',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.dark,
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Hello, Guest'), findsOneWidget);
    expect(find.text('Promotions & Offers'), findsOneWidget);
  });
}
