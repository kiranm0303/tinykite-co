import 'dart:async';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';

class ServerService {
  HttpServer? _server;
  CameraController? _cameraController;
  final StreamController<bool> _isStreamingController =
      StreamController<bool>.broadcast();

  Stream<bool> get isStreaming => _isStreamingController.stream;
  int? get port => _server?.port;
  bool get isRunning => _server != null;

  Future<int> start(CameraController cameraController) async {
    _cameraController = cameraController;

    final router = Router()
      ..get('/live', _handleMjpegStream)
      ..get('/', _handleRoot);

    final handler =
        const Pipeline().addMiddleware(logRequests()).addHandler(router.call);

    // Find an available port
    _server = await shelf_io.serve(handler, InternetAddress.anyIPv4, 0);

    return _server!.port;
  }

  Future<void> stop() async {
    _isStreamingController.add(false);
    await _server?.close(force: true);
    _server = null;
    _cameraController = null;
  }

  Response _handleRoot(Request request) {
    return Response.ok(
      '''
      <html>
        <head><title>Closeby Stream</title></head>
        <body>
          <h1>Closeby Stream</h1>
          <img src="/live" width="100%" />
        </body>
      </html>
      ''',
      headers: {'Content-Type': 'text/html'},
    );
  }

  Future<Response> _handleMjpegStream(Request request) async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return Response.internalServerError(body: 'Camera not initialized');
    }

    _isStreamingController.add(true);

    final controller = StreamController<List<int>>();

    // Start streaming frames
    _streamFrames(controller);

    return Response.ok(
      controller.stream,
      headers: {
        'Content-Type': 'multipart/x-mixed-replace; boundary=--frame',
        'Cache-Control': 'no-cache, no-store, must-revalidate',
        'Pragma': 'no-cache',
        'Expires': '0',
      },
    );
  }

  Future<void> _streamFrames(StreamController<List<int>> controller) async {
    try {
      while (!controller.isClosed && _cameraController != null) {
        try {
          // Capture frame as JPEG
          final image = await _cameraController!.takePicture();
          final bytes = await image.readAsBytes();

          // Write frame with MJPEG headers
          final frameHeader = '--frame\r\n'
              'Content-Type: image/jpeg\r\n'
              'Content-Length: ${bytes.length}\r\n'
              '\r\n';

          controller.add(frameHeader.codeUnits);
          controller.add(bytes);
          controller.add('\r\n'.codeUnits);

          // Throttle to ~10 FPS to prevent overheating
          await Future.delayed(const Duration(milliseconds: 100));
        } catch (e) {
          // Camera might be busy, skip this frame
          await Future.delayed(const Duration(milliseconds: 100));
        }
      }
    } catch (e) {
      // Stream closed or error occurred
    } finally {
      await controller.close();
      _isStreamingController.add(false);
    }
  }

  void dispose() {
    _isStreamingController.close();
  }
}
