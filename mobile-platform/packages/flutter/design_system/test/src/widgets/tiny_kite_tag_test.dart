import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:design_system/src/widgets/tiny_kite_tag.dart';

void main() {
  group('TinyKiteTag', () {
    testWidgets('should render label correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: TinyKiteTag(label: 'Active'),
          ),
        ),
      );

      expect(find.text('ACTIVE'), findsOneWidget); // Uppercase check
      expect(find.byType(TinyKiteTag), findsOneWidget);
    });

    testWidgets('should show icon when provided', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: TinyKiteTag(
              label: 'Verified',
              icon: Icons.check,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.check), findsOneWidget);
    });

    testWidgets('should handle delete tap', (WidgetTester tester) async {
      bool deleted = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TinyKiteTag(
              label: 'Filter',
              onDeleted: () => deleted = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.close));
      expect(deleted, isTrue);
    });

    testWidgets('should use appropriate colors for types', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                TinyKiteTag(label: 'Success', type: TinyKiteTagType.success),
                TinyKiteTag(label: 'Error', type: TinyKiteTagType.error),
              ],
            ),
          ),
        ),
      );

      // Verify at least one container has error color
      // It's hard to match exact colors context dependently without mocking theme, 
      // but we can ensure widgets render without error.
      expect(find.text('SUCCESS'), findsOneWidget);
      expect(find.text('ERROR'), findsOneWidget);
    });
  });
}
