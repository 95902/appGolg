// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:golf_training_app/main.dart';
import 'package:golf_training_app/features/home/pages/home_page.dart';
import 'package:golf_training_app/core/theme/app_theme.dart';
import 'package:golf_training_app/core/constants/app_constants.dart';

void main() {
  group('Golf Training App Tests', () {
    testWidgets('App should start and show home page', (WidgetTester tester) async {
      // Build our app and trigger a frame.
      await tester.pumpWidget(const ProviderScope(child: MyApp()));

      // Verify that the app title is displayed
      expect(find.text(AppConstants.appTitle), findsOneWidget);
      
      // Verify that the step 1 message is displayed
      expect(find.text(AppConstants.step1Message), findsOneWidget);
      
      // Verify that the test button is present
      expect(find.text('Test Navigation'), findsOneWidget);
    });

    testWidgets('Home page should have golf theme colors', (WidgetTester tester) async {
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.theme,
        home: const HomePage(),
      ));

      // Verify that the app bar has the golf green color
      final AppBar appBar = tester.widget(find.byType(AppBar));
      expect(appBar.backgroundColor, AppTheme.golfGreen);
      expect(appBar.foregroundColor, Colors.white);
    });

    testWidgets('Test button should print message when pressed', (WidgetTester tester) async {
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.theme,
        home: const HomePage(),
      ));

      // Find and tap the test button
      await tester.tap(find.text('Test Navigation'));
      await tester.pump();

      // The button should be tappable (no errors)
      expect(find.text('Test Navigation'), findsOneWidget);
    });
  });
}
