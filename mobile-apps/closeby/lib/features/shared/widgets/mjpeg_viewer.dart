import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class MjpegViewer extends StatefulWidget {
  final String url;
  final bool isLive;

  const MjpegViewer({
    super.key,
    required this.url,
    this.isLive = true,
  });

  @override
  State<MjpegViewer> createState() => _MjpegViewerState();
}

class _MjpegViewerState extends State<MjpegViewer> {
  http.Client? _client;
  StreamSubscription? _subscription;
  Uint8List? _currentFrame;
  bool _isConnecting = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _connectToStream();
  }

  @override
  void dispose() {
    _cleanup();
    super.dispose();
  }

  void _cleanup() {
    _subscription?.cancel();
    _subscription = null;
    _client?.close();
    _client = null;
  }

  Future<void> _connectToStream() async {
    setState(() {
      _isConnecting = true;
      _error = null;
    });

    try {
      _client = http.Client();
      final request = http.Request('GET', Uri.parse(widget.url));
      final response = await _client!.send(request);

      if (response.statusCode != 200) {
        throw Exception('Server returned ${response.statusCode}');
      }

      // Parse MJPEG stream
      _subscription = _parseMjpegStream(response.stream).listen(
        (frame) {
          if (mounted) {
            setState(() {
              _currentFrame = frame;
              _isConnecting = false;
            });
          }
        },
        onError: (error) {
          if (mounted) {
            setState(() {
              _error = error.toString();
              _isConnecting = false;
            });
          }
        },
        onDone: () {
          if (mounted && widget.isLive) {
            // Reconnect if it's a live stream
            Future.delayed(const Duration(seconds: 2), () {
              if (mounted) {
                _connectToStream();
              }
            });
          }
        },
        cancelOnError: false,
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isConnecting = false;
        });
      }
    }
  }

  Stream<Uint8List> _parseMjpegStream(Stream<List<int>> byteStream) async* {
    final buffer = <int>[];

    await for (final chunk in byteStream) {
      buffer.addAll(chunk);

      // Look for JPEG markers
      while (buffer.length > 2) {
        // Find JPEG start marker (0xFF 0xD8)
        final startIndex = _findSequence(buffer, [0xFF, 0xD8]);
        if (startIndex == -1) {
          buffer.clear();
          break;
        }

        // Find JPEG end marker (0xFF 0xD9)
        final endIndex = _findSequence(
          buffer.sublist(startIndex + 2),
          [0xFF, 0xD9],
        );

        if (endIndex == -1) {
          // Keep buffer from start marker and wait for more data
          buffer.removeRange(0, startIndex);
          break;
        }

        // Extract complete JPEG frame
        final frameEnd = startIndex + 2 + endIndex + 2;
        final frame = Uint8List.fromList(buffer.sublist(startIndex, frameEnd));
        yield frame;

        // Remove processed data from buffer
        buffer.removeRange(0, frameEnd);
      }
    }
  }

  int _findSequence(List<int> data, List<int> sequence) {
    for (int i = 0; i <= data.length - sequence.length; i++) {
      bool found = true;
      for (int j = 0; j < sequence.length; j++) {
        if (data[i + j] != sequence[j]) {
          found = false;
          break;
        }
      }
      if (found) return i;
    }
    return -1;
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return _buildError();
    }

    if (_isConnecting || _currentFrame == null) {
      return _buildLoading();
    }

    return Image.memory(
      _currentFrame!,
      gaplessPlayback: true,
      fit: BoxFit.contain,
    );
  }

  Widget _buildLoading() {
    return Container(
      color: Colors.black,
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.white),
            SizedBox(height: 16),
            Text(
              'Connecting...',
              style: TextStyle(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError() {
    return Container(
      color: Colors.black,
      child: Center(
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
              'Connection Error',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                _cleanup();
                _connectToStream();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
