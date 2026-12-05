// This is a basic Flutter widget test for Tomathics app.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tomathics_app/main.dart';

void main() {
  testWidgets('App builds without errors', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const TomathicsApp());

    // Verify that the app builds correctly
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}