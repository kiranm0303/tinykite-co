import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/models/server_info.dart';
import 'viewer_screen.dart';
import 'dart:convert';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../shared/services/nsd_service.dart';
import '../logic/discovery_state.dart';

class MonitorDashboard extends ConsumerStatefulWidget {
  const MonitorDashboard({super.key});

  @override
  ConsumerState<MonitorDashboard> createState() => _MonitorDashboardState();
}

class _MonitorDashboardState extends ConsumerState<MonitorDashboard> {
  @override
  void initState() {
    super.initState();
    // Start discovery when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(discoveryProvider.notifier).startDiscovery();
    });
  }

  @override
  void dispose() {
    ref.read(discoveryProvider.notifier).stopDiscovery();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(discoveryProvider);
    final discoveryState = ref.watch(discoveryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Viewer'),
        backgroundColor: Colors.purple,
      ),
      body: _buildBody(discoveryState),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.bug_report),
        onPressed: () {
          // Manual connection for testing with ADT forward or Web
          final serverInfo = ServerInfo(
            ip: '10.0.2.2',
            port: 8080,
            deviceId: 'manual-debug',
            fingerprint: 'unknown',
          );
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ViewerScreen(serverInfo: serverInfo),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody(DiscoveryState state) {
    if (state.error != null) {
      return _buildError(state.error!);
    }

    return Column(
      children: [
        // Header
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.purple.shade50,
          child: Row(
            children: [
              if (state.isScanning) ...[
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Text(
                  state.isScanning
                      ? 'Scanning for cameras...'
                      : 'Not scanning',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Camera List
        Expanded(
          child: state.services.isEmpty
              ? _buildEmptyState(state.isScanning)
              : _buildCameraList(state.services),
        ),
      ],
    );
  }

  Widget _buildEmptyState(bool isScanning) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isScanning ? Icons.search : Icons.videocam_off,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              isScanning ? 'Searching for cameras...' : 'No cameras found',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Make sure the Broadcaster is running\non the same WiFi network',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.developer_mode),
              label: const Text('Manual Connect (Emulator)'),
              onPressed: () {
                final serverInfo = ServerInfo(
                  ip: '10.0.2.2',
                  port: 8080,
                  deviceId: 'manual-emulator',
                  fingerprint: 'unknown',
                );
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ViewerScreen(serverInfo: serverInfo),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
              ElevatedButton.icon(
              icon: const Icon(Icons.web),
              label: const Text('Connect Localhost (Web/Desktop)'),
              onPressed: () {
                final serverInfo = ServerInfo(
                  ip: '127.0.0.1',
                  port: 8080,
                  deviceId: 'web-debug',
                  fingerprint: 'unknown',
                );
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ViewerScreen(serverInfo: serverInfo),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('Scan QR Code'),
              onPressed: () => _showQrScanner(context),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              icon: const Icon(Icons.wifi_tethering),
              label: const Text('Connect by IP'),
              onPressed: () => _showManualConnectDialog(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraList(List<DiscoveredService> services) {
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: services.length,
      itemBuilder: (context, index) {
        final service = services[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Colors.purple,
              child: Icon(Icons.videocam, color: Colors.white),
            ),
            title: Text(
              service.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text('${service.host}:${service.port}'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              // Construct temporary ServerInfo from discovery
              // In production we would probably handshake or verify fingerprint first
              final serverInfo = ServerInfo(
                ip: service.host,
                port: service.port,
                deviceId: service.name, // Use name as ID for now
                fingerprint: 'unknown',
              );
              
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ViewerScreen(serverInfo: serverInfo),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildError(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.red,
              size: 64,
            ),
            const SizedBox(height: 16),
            const Text(
              'Discovery Error',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                ref.read(discoveryProvider.notifier).startDiscovery();
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  void _showManualConnectDialog(BuildContext context) {
    final ipController = TextEditingController(text: '192.168.');
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Connect by IP'),
        content: TextField(
          controller: ipController,
          decoration: const InputDecoration(
            labelText: 'Monitor IP Address',
            hintText: 'e.g. 192.168.86.56',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final ip = ipController.text.trim();
              if (ip.isNotEmpty) {
                Navigator.of(context).pop();
                final serverInfo = ServerInfo(
                  ip: ip,
                  port: 8080,
                  deviceId: 'manual-ip',
                  fingerprint: 'unknown',
                );
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ViewerScreen(serverInfo: serverInfo),
                  ),
                );
              }
            },
            child: const Text('Connect'),
          ),
        ],
      ),
    );
  }
  void _showQrScanner(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          width: 300,
          height: 400,
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Text(
                'Scan Monitor QR Code',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: MobileScanner(
                  onDetect: (capture) {
                    final List<Barcode> barcodes = capture.barcodes;
                    for (final barcode in barcodes) {
                      if (barcode.rawValue != null) {
                        try {
                          final json = jsonDecode(barcode.rawValue!);
                          final serverInfo = ServerInfo.fromJson(json);
                          
                          // Close scanner
                          Navigator.of(context).pop();
                          
                          // Connect
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ViewerScreen(serverInfo: serverInfo),
                            ),
                          );
                          return; // Stop after first valid code
                        } catch (e) {
                          // Ignore invalid QR codes
                        }
                      }
                    }
                  },
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
