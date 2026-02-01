import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:design_system/design_system.dart';

void main() {
  group('TinyKite Components', () {
    testWidgets('TinyKiteGradientButton renders correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        TinyKiteThemeScope(
          theme: DefaultTinyKiteTheme(),
          child: MaterialApp(
            home: Scaffold(
              body: TinyKiteGradientButton(
                text: 'Test Button',
                onPressed: () {},
                icon: Icons.add,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Test Button'), findsOneWidget);
      expect(find.byIcon(Icons.add), findsOneWidget);
    });

    testWidgets('TinyKiteIconCircle renders correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        TinyKiteThemeScope(
          theme: DefaultTinyKiteTheme(),
          child: const MaterialApp(
            home: Scaffold(
              body: TinyKiteIconCircle(
                icon: Icons.star,
                size: 100,
              ),
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.star), findsOneWidget);
    });

    testWidgets('TinyKiteProgressBar renders correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        TinyKiteThemeScope(
          theme: DefaultTinyKiteTheme(),
          child: MaterialApp(
            home: Scaffold(
              body: TinyKiteProgressBar(
                currentStep: 2,
                totalSteps: 4,
                onStepTapped: (step) {},
              ),
            ),
          ),
        ),
      );

      expect(find.text('Step 2 of 4'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);
    });
  });
}
