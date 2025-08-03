import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:golf_training_app/main.dart';

void main() {
  group('Golf Training App Tests', () {
    testWidgets('App should start and show home page', (WidgetTester tester) async {
      // Build our app and trigger a frame.
      await tester.pumpWidget(const ProviderScope(child: MyApp()));

      // Verify that the app title is displayed
      expect(find.text('Golf Training'), findsOneWidget);
      
      // Verify that the step 1 message is displayed
      expect(find.text('Étape 1: Structure de base ✅'), findsOneWidget);
      
      // Verify that the test button is present
      expect(find.text('Test Navigation'), findsOneWidget);
      
      // Verify that the new components test button is present
      expect(find.text('Tester Composants UI'), findsOneWidget);
    });

    testWidgets('Test button should be tappable', (WidgetTester tester) async {
      await tester.pumpWidget(const ProviderScope(child: MyApp()));

      // Find and tap the test button
      await tester.tap(find.text('Test Navigation'));
      await tester.pump();

      // The button should be tappable (no errors)
      expect(find.text('Test Navigation'), findsOneWidget);
    });
  });
} 