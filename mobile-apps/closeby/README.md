# Closeby

A production-grade, local-network video streaming application built with Flutter by **Tinykite**.

## Features

### Broadcaster Mode (Server)
- Automatic rear camera initialization
- Embedded HTTP server for video streaming
- MJPEG video stream at `/live` endpoint
- mDNS service advertisement (zero-config discovery)
- Screen wake lock to prevent sleep
- Proper lifecycle management

### Viewer Mode (Client)
- Automatic network service discovery
- Real-time dashboard of available cameras
- Full-screen MJPEG video player
- Graceful handling of network disconnects
- Reconnection with visual feedback

## Technical Stack

- **State Management**: flutter_riverpod
- **Navigation**: go_router
- **Camera**: camera package
- **HTTP Server**: shelf + shelf_router
- **Network Discovery**: nsd (mDNS)
- **Device Management**: wakelock_plus, permission_handler

## Architecture

The app uses a Feature-First Layered Architecture:

```
lib/
├── main.dart
├── features/
│   ├── broadcast/          # Server logic
│   │   ├── logic/          # BroadcastStateProvider, ServerService
│   │   └── ui/             # BroadcastScreen
│   ├── monitor/            # Client logic
│   │   ├── logic/          # DiscoveryStateProvider
│   │   └── ui/             # MonitorDashboard, VideoPlayerScreen
│   └── shared/
│       ├── services/       # NsdService (Interface + Implementation)
│       └── widgets/        # MJPEGViewerWidget
```

## Setup

1. Ensure you have Flutter installed (3.0.0 or higher)
2. Run `flutter pub get` to install dependencies
3. Run on a physical device (recommended for best camera/network performance)

### Android
- Permissions are configured in `AndroidManifest.xml`
- Minimum SDK: 21 (Android 5.0)

### iOS
- Permissions are configured in `Info.plist`
- Required keys: `NSCameraUsageDescription`, `NSLocalNetworkUsageDescription`, `NSBonjourServices`
- Minimum iOS: 12.0

## Running the App

```bash
flutter run
```

## Testing

### Unit Tests
```bash
flutter test
```

### Integration Tests
```bash
flutter test integration_test/app_test.dart
```

## Usage

1. **Setup Broadcaster**:
   - Launch Closeby on the device with the camera
   - Tap "Broadcaster"
   - Grant camera permissions
   - The device will advertise itself on the network

2. **Setup Viewer**:
   - Launch Closeby on your viewing device
   - Tap "Viewer"
   - Wait for automatic discovery
   - Tap on the discovered camera to view the stream

## Network Requirements

- Both devices must be on the same WiFi network
- The network must support multicast/mDNS
- No port forwarding or manual configuration required

## Streaming Protocol

The app uses MJPEG (Motion JPEG) over HTTP:
- Simple and reliable
- ~10-15 FPS to prevent device overheating
- Content-Type: `multipart/x-mixed-replace; boundary=--frame`

## CI/CD

The project includes a GitHub Actions workflow that:
- Runs `flutter analyze`
- Executes unit tests with coverage
- Runs integration tests on iOS Simulator and Android Emulator
- Builds release APK and iOS app

## About

Closeby is developed by [Tinykite](https://tinykite.co) - Tiny Kite LTD.

## License

This is a sample project for demonstration purposes.
