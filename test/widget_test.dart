import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cirunay_navigation_app/calculator_screen.dart';
import 'package:cirunay_navigation_app/dashboard_page.dart';
import 'package:cirunay_navigation_app/image_upload_page.dart';
import 'package:cirunay_navigation_app/login_screen.dart';
import 'package:cirunay_navigation_app/register_screen.dart';
import 'package:cirunay_navigation_app/social_media/post_card.dart';
import 'package:cirunay_navigation_app/social_media/social_media.dart';

void main() {
  testWidgets('LoginScreen and RegisterScreen form validations work', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pump();
    expect(find.text('Enter your email address.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);

    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();
    expect(find.byType(RegisterScreen), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'invalid-email',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      '12345',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm Password'),
      '67890',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Register'));
    await tester.pump();

    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Use at least 6 characters.'), findsOneWidget);
    expect(find.text('Passwords do not match.'), findsOneWidget);

    await tester.tap(find.text('Back to Login'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('Dashboard shows signed-in email and opens ImageUploadPage', (
    WidgetTester tester,
  ) async {
    const accountEmail = 'studenta@example.com';

    await tester.pumpWidget(
      const MaterialApp(home: DashboardPage(username: accountEmail)),
    );
    expect(find.text('Welcome, $accountEmail!'), findsOneWidget);

    final dashboardList = find.byType(ListView);
    await tester.dragUntilVisible(
      find.text('Manage Student Records'),
      dashboardList,
      const Offset(0, -150),
    );
    expect(find.text('Manage Student Records'), findsOneWidget);

    final uploadNavButton = find.text('Upload Image');
    await tester.dragUntilVisible(
      uploadNavButton,
      dashboardList,
      const Offset(0, -150),
    );
    await tester.pumpAndSettle();
    expect(uploadNavButton, findsOneWidget);

    await tester.tap(uploadNavButton);
    await tester.pumpAndSettle();
    expect(find.byType(ImageUploadPage), findsOneWidget);
    expect(find.text('No image selected'), findsOneWidget);
  });

  testWidgets('CalculatorScreen performs arithmetic operations', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: CalculatorScreen()));
    await tester.enterText(
      find.widgetWithText(TextField, 'First Number'),
      '20',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Second Number'),
      '5',
    );

    final addButton = find.text('+');
    await tester.ensureVisible(addButton);
    await tester.pumpAndSettle();
    await tester.tap(addButton);
    await tester.pump();
    expect(find.text('25.0'), findsOneWidget);
  });

  testWidgets('SocialMediaPage creates post under signed-in email', (
    WidgetTester tester,
  ) async {
    const accountEmail = 'studenta@example.com';

    await tester.pumpWidget(
      const MaterialApp(home: SocialMediaPage(username: accountEmail)),
    );
    await tester.tap(find.byTooltip('Create Post'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Caption'),
      'Firebase Auth Post',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Image URL'),
      'https://res.cloudinary.com/ok4yitxw/image/upload/sample.jpg',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Submit Post'));
    await tester.pumpAndSettle();

    final newCard = find.ancestor(
      of: find.text('Firebase Auth Post'),
      matching: find.byType(PostCard),
    );
    expect(newCard, findsOneWidget);
    expect(
      find.descendant(of: newCard, matching: find.text(accountEmail)),
      findsOneWidget,
    );
  });
}
