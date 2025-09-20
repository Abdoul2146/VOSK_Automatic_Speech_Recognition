// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vosk_asr/main.dart';

void main() {
  testWidgets('VoskOfflineDemo widget builds', (WidgetTester tester) async {
    // Build the VoskOfflineDemo widget and trigger a frame.
    await tester.pumpWidget(const MaterialApp(home: VoskOfflineDemo()));

    // Verify that the app bar title is present.
    expect(find.text('Vosk Offline ASR'), findsOneWidget);
    // Verify that the recognition button is present.
    expect(find.byType(ElevatedButton), findsOneWidget);
  });
}
