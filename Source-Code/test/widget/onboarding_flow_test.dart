import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:groom_go/app.dart';
import 'package:groom_go/core/constants/app_constants.dart';
import 'package:groom_go/core/theme/app_theme.dart';
import 'package:groom_go/core/widgets/widgets.dart';
import 'package:groom_go/features/onboarding/screens/login_screen.dart';
import 'package:groom_go/features/onboarding/screens/register_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Splash navigates to Onboarding, Skip goes to Welcome, Guest enters Home',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: GroomGoApp()));
    expect(find.text(AppConstants.appName), findsOneWidget);

    // Wait for splash timer
    await tester.pump(const Duration(milliseconds: 1400));
    await tester.pumpAndSettle();
    expect(find.text('Find top-rated salons around you'), findsOneWidget);

    // Advance slide via Continue
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Pick your stylist & exact time slot'), findsOneWidget);

    // Skip to Welcome
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Look sharp.\nBook smarter.'), findsOneWidget);

    // Guest entry -> Home
    await tester.ensureVisible(find.text('Continue as Guest'));
    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();
    expect(find.text('Hello, Guest'), findsOneWidget);
    expect(find.text('Promotions & Offers'), findsOneWidget);
  });

  testWidgets('Login screen validates empty/invalid fields before submit',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          home: const LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final submitBtn = find.widgetWithText(AppButton, 'Sign In');
    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();
    expect(find.text('Please enter your email address'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'bad-email');
    await tester.enterText(find.byType(TextFormField).last, '123');
    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Password must be at least 6 characters'), findsOneWidget);
  });

  testWidgets('Registration screen validates all fields and terms checkbox',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          home: const RegisterScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final submitBtn = find.widgetWithText(AppButton, 'Create Account');
    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    expect(find.text('Please enter your full name'), findsOneWidget);
    expect(find.text('Please enter your email address'), findsOneWidget);
    expect(find.text('Please enter your phone number'), findsOneWidget);
    expect(find.text('Please create a password'), findsOneWidget);
    expect(find.text('Please confirm your password'), findsOneWidget);
    expect(find.text('Please accept the terms to continue'), findsOneWidget);
  });
}
