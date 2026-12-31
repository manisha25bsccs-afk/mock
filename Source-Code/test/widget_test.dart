import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:groom_go/app.dart';
import 'package:groom_go/core/constants/app_constants.dart';

void main() {
  testWidgets('GroomGo app launches and displays design system showcase', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: GroomGoApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppConstants.appName), findsWidgets);
    expect(find.text('Material 3 Design System'), findsOneWidget);
  });
}
