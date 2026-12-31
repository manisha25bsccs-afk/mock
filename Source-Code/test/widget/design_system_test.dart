import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:groom_go/core/theme/app_colors.dart';
import 'package:groom_go/core/theme/app_theme.dart';
import 'package:groom_go/core/theme/theme_provider.dart';
import 'package:groom_go/core/widgets/widgets.dart';
import 'package:groom_go/features/design_system/screens/design_system_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Theme toggle switches between light and dark mode', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: Consumer(
          builder: (context, ref, _) => MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: ref.watch(themeModeProvider),
            home: const DesignSystemScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Initially light mode
    expect(find.byTooltip('Switch to dark theme'), findsOneWidget);
    final lightCtx = tester.element(find.byType(Scaffold).first);
    expect(lightCtx.theme.brightness, Brightness.light);
    expect(lightCtx.colorScheme.surface, AppColors.cream);

    // Toggle to dark mode
    await tester.tap(find.byTooltip('Switch to dark theme'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Switch to light theme'), findsOneWidget);
    final darkCtx = tester.element(find.byType(Scaffold).first);
    expect(darkCtx.theme.brightness, Brightness.dark);
    expect(darkCtx.colorScheme.surface, AppColors.charcoal);
  });

  testWidgets('Reusable button, search, segmented tabs and nav interact cleanly',
      (tester) async {
    var tapped = false;
    var selectedSegment = 0;
    var selectedNav = 0;
    var searchValue = '';

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            return Scaffold(
              body: Column(
                children: [
                  AppButton(
                    label: 'Confirm',
                    onPressed: () => setState(() => tapped = true),
                  ),
                  AppSearchBar(
                    onChanged: (v) => searchValue = v,
                  ),
                  AppSegmentedTabs(
                    labels: const ['Upcoming', 'Completed', 'Cancelled'],
                    selectedIndex: selectedSegment,
                    onChanged: (i) => setState(() => selectedSegment = i),
                  ),
                  const StatusPill(label: 'Open now', tone: StatusTone.success),
                  const RatingBadge(rating: 4.8, reviewCount: 120),
                ],
              ),
              bottomNavigationBar: AppBottomNavBar(
                currentIndex: selectedNav,
                onDestinationSelected: (i) => setState(() => selectedNav = i),
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Confirm'));
    expect(tapped, isTrue);

    await tester.enterText(find.byType(TextField), 'fade');
    await tester.pump();
    expect(searchValue, 'fade');
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump();
    expect(searchValue, '');

    await tester.tap(find.text('Completed'));
    await tester.pumpAndSettle();
    expect(selectedSegment, 1);

    await tester.tap(find.text('Bookings'));
    await tester.pumpAndSettle();
    expect(selectedNav, 2);

    expect(find.text('Open now'), findsOneWidget);
    expect(find.text('4.8'), findsOneWidget);
    expect(find.text('(120)'), findsOneWidget);
  });
}
