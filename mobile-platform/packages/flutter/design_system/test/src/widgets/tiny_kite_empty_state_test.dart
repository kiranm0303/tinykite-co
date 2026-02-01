import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:design_system/src/widgets/tiny_kite_empty_state.dart';

void main() {
  group('TinyKiteEmptyState', () {
    testWidgets('should render title and message', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: TinyKiteEmptyState(
              title: 'Nothing here',
              message: 'Try searching for something else.',
            ),
          ),
        ),
      );

      expect(find.text('Nothing here'), findsOneWidget);
      expect(find.text('Try searching for something else.'), findsOneWidget);
    });

    testWidgets('should render icon', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: TinyKiteEmptyState(
              title: 'Empty',
              icon: Icons.inbox,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.inbox), findsOneWidget);
    });

    testWidgets('should render action button and handle tap', (WidgetTester tester) async {
      bool pressed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TinyKiteEmptyState(
              title: 'Error',
              actionLabel: 'Retry',
              onActionPressed: () => pressed = true,
            ),
          ),
        ),
      );

      expect(find.text('Retry'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      expect(pressed, isTrue);
    });
  });
}
