import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:groom_go/app.dart';
import 'package:groom_go/core/constants/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('GroomGo app boots at splash and routes to onboarding', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: GroomGoApp(),
      ),
    );

    expect(find.text(AppConstants.appName), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1400));
    await tester.pumpAndSettle();
    expect(find.text('Find top-rated salons around you'), findsOneWidget);
  });
}
