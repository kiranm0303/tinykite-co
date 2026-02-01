import 'package:flutter/material.dart';
import '../../../../core/models/server_info.dart';
import '../../../../core/models/closeby_event.dart';
import '../../../../core/platform/closeby_platform.dart';
import '../../shared/widgets/mjpeg_viewer.dart';

class ViewerScreen extends StatefulWidget {
  final ServerInfo serverInfo;

  const ViewerScreen({super.key, required this.serverInfo});

  @override
  State<ViewerScreen> createState() => _ViewerScreenState();
}

class _ViewerScreenState extends State<ViewerScreen> {
  final List<ClosebyEvent> _events = [];
  bool _isConnected = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _connect();
  }

  Future<void> _connect() async {
    try {
      // Connect to the monitor
      await ClosebyPlatform.instance.networkConnect(widget.serverInfo);
      setState(() {
        _isConnected = true;
      });

      // Listen for events
      ClosebyPlatform.instance.events.listen((event) {
        if (mounted) {
          setState(() {
            _events.insert(0, event); // Add newest to top
          });
        }
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Monitor'),
        backgroundColor: Colors.purple,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    // Helper to build the main content
    return Column(
      children: [
        // Header Status
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.purple.shade50,
          child: Column(
            children: [
               Row(
                children: [
                  Icon(
                    _isConnected ? Icons.circle : Icons.error,
                    color: _isConnected ? Colors.green : Colors.red,
                    size: 14,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _isConnected ? 'Connected to ${widget.serverInfo.ip}' : 'Not Connected',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    'Error: $_error',
                    style: const TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ),
              if (!_isConnected)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          decoration: const InputDecoration(
                            labelText: 'Monitor IP',
                            hintText: '10.0.2.2',
                            isDense: true,
                            border: OutlineInputBorder(),
                          ),
                          onSubmitted: (value) {
                             if (value.isNotEmpty) {
                                // Re-connect with new IP
                                final newInfo = widget.serverInfo.copyWith(ip: value);
                                ClosebyPlatform.instance.networkConnect(newInfo).then((_) {
                                  setState(() {
                                    _isConnected = true;
                                    _error = null;
                                  });
                                }).catchError((e) {
                                  setState(() {
                                    _error = e.toString();
                                  });
                                });
                             }
                          },
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.refresh),
                        onPressed: _connect,
                      )
                    ],
                  ),
                ),
            ],
          ),
        ),

        // Video Feed
        if (widget.serverInfo.videoUrl.isNotEmpty)
          Expanded(
            flex: 3,
            child: Container(
              color: Colors.black,
              child: MjpegViewer(
                url: widget.serverInfo.videoUrl,
                isLive: true,
              ),
            ),
          ),

        // Timeline
        Expanded(
          flex: 2,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                color: Colors.grey.shade200,
                child: const Row(
                  children: [
                    Icon(Icons.timeline, size: 16),
                    SizedBox(width: 8),
                    Text(
                      'Event Timeline',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _events.isEmpty
                    ? const Center(
                        child: Text(
                          'Waiting for events...',
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        itemCount: _events.length,
                        itemBuilder: (context, index) {
                          final event = _events[index];
                          return _buildEventCard(event);
                        },
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEventCard(ClosebyEvent event) {
    Color color = Colors.grey;
    IconData icon = Icons.info;

    switch (event.type) {
      case ClosebyEventType.alert:
        color = Colors.red;
        icon = Icons.warning;
        break;
      case ClosebyEventType.state:
        color = Colors.blue;
        icon = Icons.timeline;
        break;
      case ClosebyEventType.telemetry:
        color = Colors.green;
        icon = Icons.speed;
        break;
      default:
        break;
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(event.type.name.toUpperCase()),
        subtitle: Text(event.payload.toString()),
        trailing: Text(
          '${event.timestamp.hour}:${event.timestamp.minute}:${event.timestamp.second}',
          style: const TextStyle(fontSize: 12),
        ),
      ),
    );
  }
}
