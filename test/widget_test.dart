// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:faith_companion/app.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      const ProviderScope(
        child: FaithCompanionApp(),
      ),
    );

    // Verify splash screen or initial content
    expect(find.text('Faith Companion'), findsOneWidget);
    
    // Since splash screen has a timer, we might need to pump and settle if we want to see Home
    // For a basic smoke test, checking for the app title is sufficient for now.
  });
}
