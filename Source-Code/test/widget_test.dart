import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:groom_go/app.dart';
import 'package:groom_go/core/constants/app_constants.dart';

void main() {
  testWidgets('GroomGo app launches and displays setup screen', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: GroomGoApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppConstants.appName), findsOneWidget);
    expect(find.text(AppConstants.appTagline), findsOneWidget);
    expect(find.text('Project setup ready'), findsOneWidget);
  });
}
