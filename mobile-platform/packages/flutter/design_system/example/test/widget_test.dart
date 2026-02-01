// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:design_system_example/main.dart';

void main() {
  testWidgets('Design System Example App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const DesignSystemExampleApp());

    // Verify that the app title and section headers are present.
    expect(find.text('Design System Demo'), findsOneWidget);
    expect(find.text('Buttons'), findsOneWidget);
    expect(find.text('Text Fields'), findsOneWidget);
    expect(find.text('Icons'), findsOneWidget);
  });
}
