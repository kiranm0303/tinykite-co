import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/models/server_info.dart';
import '../monitor/ui/viewer_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Closeby'),
        centerTitle: true,
        backgroundColor: Colors.teal,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.cast,
                size: 100,
                color: Colors.teal,
              ),
              const SizedBox(height: 24),
              const Text(
                'Closeby',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Local Network Video Streaming',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 48),

              // Broadcaster Button
              _ModeButton(
                icon: Icons.videocam,
                title: 'Broadcaster',
                subtitle: 'Start broadcasting camera feed',
                color: Colors.blue,
                onPressed: () => context.push('/broadcast'),
              ),

              const SizedBox(height: 16),

              // Viewer Button
              _ModeButton(
                icon: Icons.tv,
                title: 'Viewer',
                subtitle: 'View camera feeds',
                color: Colors.purple,
                onPressed: () => context.push('/monitor'),
              ),

              const SizedBox(height: 16),

              // Debug Button (Failsafe)
              TextButton.icon(
                icon: const Icon(Icons.bug_report),
                label: const Text('Direct Connect (Emulator 10.0.2.2)'),
                onPressed: () {
                   final serverInfo = ServerInfo(
                    ip: '10.0.2.2',
                    port: 8080,
                    deviceId: 'debug',
                    fingerprint: 'unknown',
                  );
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ViewerScreen(serverInfo: serverInfo),
                    ),
                  );
                },
              ),

              const Spacer(),

              const Text(
                'Make sure both devices are on the same WiFi network',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onPressed;

  const _ModeButton({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: color,
                child: Icon(icon, color: Colors.white, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios),
            ],
          ),
        ),
      ),
    );
  }
}
