// test/widget_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weatherly/main.dart'; // ensure this file exports WeatherlyApp

void main() {
  testWidgets('App builds and shows MaterialApp', (WidgetTester tester) async {
    // Build the app
    await tester.pumpWidget(const WeatherlyApp());

    // Let any initial frames settle
    await tester.pumpAndSettle(const Duration(milliseconds: 500));

    // Verify MaterialApp (or at least one widget from your app) exists
    expect(find.byType(MaterialApp), findsOneWidget);

    // Optionally verify the splash title or logo exists if you have it
    expect(find.text('Weatherly'), findsWidgets); // adapt if your app shows "Weatherly" text
  });
}
