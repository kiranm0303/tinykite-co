import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'features/home/home_screen.dart';
import 'features/broadcast/ui/broadcast_screen.dart';
import 'features/monitor/ui/monitor_dashboard.dart';
import 'features/monitor/ui/video_player_screen.dart';
import 'features/shared/services/nsd_service.dart';

void main() {
  runApp(
    const ProviderScope(
      child: ClosebyApp(),
    ),
  );
}

class ClosebyApp extends StatelessWidget {
  const ClosebyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Closeby',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      routerConfig: _router,
    );
  }
}

final _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/broadcast',
      builder: (context, state) => const BroadcastScreen(),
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
);
