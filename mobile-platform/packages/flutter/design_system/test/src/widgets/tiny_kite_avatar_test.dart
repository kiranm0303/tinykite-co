import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:design_system/src/widgets/tiny_kite_avatar.dart';

void main() {
  group('TinyKiteAvatar', () {
    testWidgets('should render initials when no image', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: TinyKiteAvatar(name: 'John Doe'),
          ),
        ),
      );

      expect(find.text('JD'), findsOneWidget);
      expect(find.byType(CircleAvatar), findsOneWidget);
    });

    testWidgets('should render single initial', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: TinyKiteAvatar(name: 'Arun'),
          ),
        ),
      );

      expect(find.text('A'), findsOneWidget);
    });

    testWidgets('should show online indicator', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: TinyKiteAvatar(
              name: 'John',
              isOnline: true,
            ),
          ),
        ),
      );

      // Find the green indicator
      final container = find.byWidgetPredicate((widget) {
        if (widget is Container && widget.decoration is BoxDecoration) {
          final decoration = widget.decoration as BoxDecoration;
          return decoration.color == Colors.green && decoration.shape == BoxShape.circle;
        }
        return false;
      });
      
      expect(container, findsOneWidget);
    });

    testWidgets('should handle tap', (WidgetTester tester) async {
      bool tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TinyKiteAvatar(
              name: 'Tap',
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(TinyKiteAvatar));
      expect(tapped, isTrue);
    });
  });
}
