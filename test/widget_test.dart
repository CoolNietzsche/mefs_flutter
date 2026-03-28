import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mefs/main.dart';

void main() {
  testWidgets('MEFS app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MEFSApp());

    // Verify that the splash screen or login screen is shown
    expect(find.byType(MaterialApp), findsOneWidget);
  });

  testWidgets('Login screen validation test', (WidgetTester tester) async {
    await tester.pumpWidget(const MEFSApp());
    await tester.pumpAndSettle();

    // The app should show either splash or login screen
    // This is a basic smoke test to ensure the app builds correctly
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
