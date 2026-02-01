import 'package:baby_monitor/features/monitor/logic/discovery_state.dart';
import 'package:baby_monitor/features/shared/services/nsd_service_mock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:baby_monitor/features/home/home_screen.dart';
import 'package:baby_monitor/features/monitor/ui/monitor_dashboard.dart';
import 'package:baby_monitor/features/monitor/ui/video_player_screen.dart';
import 'package:baby_monitor/features/shared/services/nsd_service.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Baby Monitor Integration Tests', () {
    testWidgets('Home screen navigation test', (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: _TestApp(),
        ),
      );

      // Wait for initial frame
      await tester.pumpAndSettle();

      // Verify home screen is displayed
      expect(find.text('Baby Monitor'), findsOneWidget);
      expect(find.text('Baby Station'), findsOneWidget);
      expect(find.text('Parent Station'), findsOneWidget);

      // Verify buttons are present
      expect(find.byIcon(Icons.videocam), findsOneWidget);
      expect(find.byIcon(Icons.tv), findsOneWidget);
    });

    testWidgets('Parent Station flow with mock service',
        (WidgetTester tester) async {
      final mockNsdService = MockNsdService();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            discoveryProvider.overrideWith((ref) {
              return DiscoveryNotifier(nsdService: mockNsdService);
            }),
          ],
          child: const _TestApp(),
        ),
      );

      await tester.pumpAndSettle();

      // Tap "Parent Station" button
      await tester.tap(find.text('Parent Station'));
      await tester.pumpAndSettle();

      // Verify we're on the monitor dashboard
      expect(find.text('Parent Station'), findsOneWidget);
      expect(find.text('Scanning for baby monitors...'), findsOneWidget);

      // Wait for the mock service to emit a discovered service (2 second delay in mock)
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      // Verify the discovered service appears
      expect(find.text('BabyCam-Test'), findsOneWidget);
      expect(find.text('192.168.1.100:8080'), findsOneWidget);

      // Tap on the discovered camera
      await tester.tap(find.text('BabyCam-Test'));
      await tester.pumpAndSettle();

      // Verify we're on the video player screen
      expect(find.text('BabyCam-Test'), findsWidgets);

      // Clean up
      mockNsdService.dispose();
    });

    testWidgets('Empty state when no cameras found',
        (WidgetTester tester) async {
      final mockNsdService = MockNsdService();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            discoveryProvider.overrideWith((ref) {
              return DiscoveryNotifier(nsdService: mockNsdService);
            }),
          ],
          child: const _TestApp(),
        ),
      );

      await tester.pumpAndSettle();

      // Navigate to parent station
      await tester.tap(find.text('Parent Station'));
      await tester.pumpAndSettle();

      // Stop the mock from auto-discovering
      await mockNsdService.stopDiscovery();

      await tester.pump();
      await tester.pumpAndSettle();

      // Verify scanning message
      expect(find.text('Scanning for baby monitors...'), findsOneWidget);

      // Clean up
      mockNsdService.dispose();
    });

    testWidgets('Multiple cameras discovery', (WidgetTester tester) async {
      final mockNsdService = MockNsdService();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            discoveryProvider.overrideWith((ref) {
              return DiscoveryNotifier(nsdService: mockNsdService);
            }),
          ],
          child: const _TestApp(),
        ),
      );

      await tester.pumpAndSettle();

      // Navigate to parent station
      await tester.tap(find.text('Parent Station'));
      await tester.pumpAndSettle();

      // Emit multiple services
      mockNsdService.emitDiscoveredService(
        const DiscoveredService(
          name: 'BabyCam-1111',
          host: '192.168.1.101',
          port: 8081,
        ),
      );

      mockNsdService.emitDiscoveredService(
        const DiscoveredService(
          name: 'BabyCam-2222',
          host: '192.168.1.102',
          port: 8082,
        ),
      );

      // Wait for UI to update
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      // Verify both cameras are displayed
      expect(find.text('BabyCam-1111'), findsOneWidget);
      expect(find.text('BabyCam-2222'), findsOneWidget);

      // Clean up
      mockNsdService.dispose();
    });
  });
}

class _TestApp extends StatelessWidget {
  const _TestApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/monitor',
            builder: (context, state) => const MonitorDashboard(),
          ),
          GoRoute(
            path: '/player',
            builder: (context, state) {
              final service = state.extra as DiscoveredService;
              return VideoPlayerScreen(service: service);
            },
          ),
        ],
      ),
    );
  }
}
