import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import '../logic/broadcast_state.dart';

class BroadcastScreen extends ConsumerStatefulWidget {
  const BroadcastScreen({super.key});

  @override
  ConsumerState<BroadcastScreen> createState() => _BroadcastScreenState();
}

class _BroadcastScreenState extends ConsumerState<BroadcastScreen> {
  @override
  void initState() {
    super.initState();
    // Request permissions before starting
    _requestPermissionsAndStart();
  }

  Future<void> _requestPermissionsAndStart() async {
    Map<Permission, PermissionStatus> statuses = await [
      Permission.camera,
      Permission.microphone,
      Permission.notification,
    ].request();

    if (statuses[Permission.camera]!.isGranted && 
        statuses[Permission.microphone]!.isGranted) {
      ref.read(monitorProvider.notifier).startMonitor();
    } else {
      if (mounted) {
         ScaffoldMessenger.of(context).showSnackBar(
           const SnackBar(content: Text('Permissions required for Monitor')),
         );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(monitorProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Monitor (Baby Unit)'),
        backgroundColor: Colors.blue,
      ),
      body: _buildBody(state),
    );
  }

  Widget _buildBody(MonitorState state) {
    if (state.error != null) {
      return _buildError(state.error!);
    }

    if (state.isInitializing) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.isRunning && state.serverInfo != null) {
      return _buildMonitorView(state);
    }

    return const Center(child: Text('Initializing Monitor...'));
  }

  Widget _buildMonitorView(MonitorState state) {
    // Create QR data from ServerInfo
    final qrData = jsonEncode(state.serverInfo!.toJson());

    return SingleChildScrollView(
      child: Column(
        children: [
          // Camera Preview
          Container(
            height: 300,
            color: Colors.black,
            child: const AndroidView(
              viewType: 'monitor_preview',
            ),
          ),
          
          // QR Code for Pairing
          Container(
            padding: const EdgeInsets.all(32),
            color: Colors.white,
            child: Column(
              children: [
                QrImageView(
                  data: qrData,
                  version: QrVersions.auto,
                  size: 200.0,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Scan to Pair Viewer',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Fingerprint: ${state.serverInfo!.fingerprint.substring(0, 8)}...',
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Stats / Logs
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Monitor Status',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                _buildStatusRow(
                    'Service', 'Running (Foreground)', Colors.green),
                _buildStatusRow('Camera', 'Active', Colors.green),
                _buildStatusRow('Audio', 'Active', Colors.green),
                const SizedBox(height: 24),
                const Text(
                  'Latest Event',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Text(
                    state.lastEvent?.toString() ?? 'No events yet',
                    style: const TextStyle(fontFamily: 'Courier', fontSize: 12),
                  ),
                ),
                const SizedBox(height: 32),
                ElevatedButton.icon(
                  onPressed: () {
                    ref.read(monitorProvider.notifier).stopMonitor();
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.stop),
                  label: const Text('Stop Monitor'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error, color: Colors.red, size: 64),
          const SizedBox(height: 16),
          Text(error, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
