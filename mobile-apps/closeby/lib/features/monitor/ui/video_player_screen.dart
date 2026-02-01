import 'package:flutter/material.dart';
import '../../shared/services/nsd_service.dart';
import '../../shared/widgets/mjpeg_viewer.dart';

class VideoPlayerScreen extends StatelessWidget {
  final DiscoveredService service;

  const VideoPlayerScreen({
    super.key,
    required this.service,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(service.name),
        backgroundColor: Colors.purple,
      ),
      body: Column(
        children: [
          // Video Player
          Expanded(
            child: Container(
              color: Colors.black,
              child: Center(
                child: MjpegViewer(
                  url: service.streamUrl,
                  isLive: true,
                ),
              ),
            ),
          ),

          // Info Panel
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.wifi, color: Colors.green),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Connected to ${service.name}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Stream URL: ${service.streamUrl}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
