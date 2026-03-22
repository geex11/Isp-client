// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:isp_client_app/main.dart';
import 'package:isp_client_app/firebase_options.dart';

void main() {
  setUpAll(() async {
    WidgetsFlutterBinding.ensureInitialized();
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.android,
    );
  });

  testWidgets('App starts without exceptions', (WidgetTester tester) async {
    // Build our app and wait for it to settle.
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle(const Duration(seconds: 1));

    // Ensure no uncaught exceptions were thrown during widget build/settle.
    expect(tester.takeException(), isNull);
  });
}
