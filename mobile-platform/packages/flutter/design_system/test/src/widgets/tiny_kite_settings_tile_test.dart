import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:design_system/src/widgets/tiny_kite_settings_tile.dart';

void main() {
  group('TinyKiteSettingsTile', () {
    testWidgets('should render title and subtitle', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: TinyKiteSettingsTile(
              title: 'Notifications',
              subtitle: 'Manage alerts',
            ),
          ),
        ),
      );

      expect(find.text('Notifications'), findsOneWidget);
      expect(find.text('Manage alerts'), findsOneWidget);
    });

    testWidgets('should render leading icon', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: TinyKiteSettingsTile(
              title: 'Account',
              leadingIcon: Icons.person,
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.person), findsOneWidget);
    });

    testWidgets('should handle tapping', (WidgetTester tester) async {
      bool tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TinyKiteSettingsTile(
              title: 'Logout',
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Logout'));
      expect(tapped, isTrue);
    });

    testWidgets('should show trailing widget if provided', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TinyKiteSettingsTile(
              title: 'Dark Mode',
              trailing: Switch(value: true, onChanged: (_) {}),
            ),
          ),
        ),
      );

      expect(find.byType(Switch), findsOneWidget);
      // Chevron should not appear if trailing is provided
      expect(find.byIcon(Icons.chevron_right), findsNothing);
    });

    testWidgets('should show chevron by default if tappable', (WidgetTester tester) async {
      await tester.pumpWidget(
         MaterialApp(
          home: Scaffold(
            body: TinyKiteSettingsTile(
              title: 'More',
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    });
  });
}
