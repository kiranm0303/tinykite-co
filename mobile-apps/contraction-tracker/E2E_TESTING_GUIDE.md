# E2E Testing Guide for Flutter Contraction Tracker

## Table of Contents
1. [What is the E2E Library?](#what-is-the-e2e-library)
2. [How to Write a Test](#how-to-write-a-test)
3. [How to Run a Test](#how-to-run-a-test)
4. [How to View the Video](#how-to-view-the-video)

---

## What is the E2E Library?

**E2E** stands for **End-to-End** testing. In Flutter, the `integration_test` package (formerly known as `flutter_driver`) is the official E2E testing library.

### Key Characteristics:

- **Full App Testing**: Tests the entire application from start to finish, simulating real user interactions
- **Real Device/Simulator**: Runs on actual iOS/Android devices or simulators, not just unit test environments
- **Widget Interaction**: Can tap buttons, enter text, scroll, and verify UI elements just like a real user
- **State Verification**: Validates that the app state changes correctly based on user actions
- **Integration**: Tests how different parts of your app work together (UI, services, database, etc.)

### Why Use E2E Tests?

| Test Type | What It Tests | Example |
|-----------|---------------|---------|
| **Unit Test** | Individual functions/classes in isolation | Testing a calculation function |
| **Widget Test** | Single widgets or widget trees | Testing if a button renders correctly |
| **E2E Test** | Complete user flows through the app | Testing the entire onboarding → tracking → history flow |

### Our Setup:

```yaml
# pubspec.yaml
dev_dependencies:
  integration_test:
    sdk: flutter  # Official Flutter E2E testing package
```

The `integration_test` package provides:
- `IntegrationTestWidgetsFlutterBinding` - Sets up the test environment
- `integrationDriver()` - Connects tests to the Flutter test harness
- Full access to `flutter_test` APIs for widget interaction

---

## How to Write a Test

### Test Structure

Every E2E test follows this pattern:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_application_1/main.dart' as app;

void main() {
  // 1. Initialize the test binding
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // 2. Create a test group
  group('Feature Name E2E Test', () {
    
    // 3. Setup (runs before each test)
    setUp(() async {
      // Initialize test data, databases, etc.
    });

    // 4. Teardown (runs after each test)
    tearDown(() async {
      // Clean up resources
    });

    // 5. Write test cases
    testWidgets('Test description', (WidgetTester tester) async {
      // Test code here
    });
  });
}
```

### Step-by-Step Example

Let's break down our `contraction_tracker_e2e_test.dart`:

#### Step 1: Initialize Test Environment

```dart
IntegrationTestWidgetsFlutterBinding.ensureInitialized();
```

This sets up the Flutter test framework for integration testing.

#### Step 2: Setup Test Data

```dart
setUp(() async {
  // Create temporary Hive database for testing
  final tempDir = await Directory.systemTemp.createTemp('e2e_test_');
  await Hive.initFlutter(tempDir.path);

  // Register Hive adapters
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(ContractionAdapter());
  }

  // Open boxes
  userProfileBox = await Hive.openBox<UserProfile>('userProfileBox');

  // Pre-populate data to skip onboarding
  final profile = UserProfile(
    phoneNumber: '1234567890',
    countryCode: '+1',
    language: 'en',
    isOnboardingComplete: true,
  );
  await userProfileBox.put('profile', profile);
});
```

**Why?** We create a clean test environment with known data, so tests are predictable and repeatable.

#### Step 3: Launch the App

```dart
await tester.pumpWidget(
  ProviderScope(
    overrides: [
      onboardingServiceProvider.overrideWith(
        (ref) => OnboardingService(profileBox: userProfileBox),
      ),
    ],
    child: const app.MyApp(),
  ),
);

await tester.pumpAndSettle();
```

- `pumpWidget()` - Launches the app
- `ProviderScope` - Allows us to inject test dependencies (like our test database)
- `pumpAndSettle()` - Waits for all animations and async operations to complete

#### Step 4: Interact with the UI

```dart
// Find and tap the START button
await tester.tap(find.text('START'));
await tester.pumpAndSettle();

// Simulate time passing (20 seconds)
for (int i = 0; i < 20; i++) {
  await tester.pump(const Duration(seconds: 1));
}

// Tap the STOP button
await tester.tap(find.text('STOP'));
await tester.pumpAndSettle();
```

**Common Actions:**
- `tester.tap(finder)` - Tap a widget
- `tester.enterText(finder, text)` - Type text into a field
- `tester.drag(finder, offset)` - Drag/scroll
- `tester.pump(duration)` - Advance time and rebuild UI

#### Step 5: Verify Results

```dart
// Verify the button changed back to START
expect(find.text('START'), findsOneWidget);
expect(find.text('STOP'), findsNothing);

// Verify a history row appeared
expect(find.byType(Dismissible), findsOneWidget);

// Verify the duration shows 20 seconds
expect(find.textContaining('20'), findsWidgets);
```

**Common Matchers:**
- `findsOneWidget` - Exactly one widget found
- `findsNothing` - No widgets found
- `findsWidgets` - One or more widgets found
- `findsNWidgets(n)` - Exactly n widgets found

### Advanced Example: Testing with Custom Configuration

From `contraction_tracker_511_rule_test.dart`:

```dart
testWidgets('Verify 5-1-1 rule popup appears', (WidgetTester tester) async {
  // Create a service with reduced thresholds for testing
  final testService = ContractionService(
    contractionBox: contractionBox,
    stateBox: appStateBox,
  );

  // Configure test thresholds (faster than production)
  testService.ruleMinDuration = const Duration(seconds: 10);
  testService.ruleMinInterval = const Duration(seconds: 10);
  testService.ruleMinPatternSpan = const Duration(minutes: 1);
  testService.ruleMinContractions = 3;

  // Pre-populate contractions to meet criteria
  final c1 = Contraction(
    startTime: now.subtract(const Duration(seconds: 90)),
    stopTime: now.subtract(const Duration(seconds: 75)),
  );
  await contractionBox.add(c1);

  // Launch app with custom service
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        contractionServiceProvider.overrideWith((ref) => testService),
      ],
      child: const app.MyApp(),
    ),
  );

  // Perform actions and verify popup appears
  await tester.tap(find.text('START'));
  // ... wait and stop ...
  expect(find.textContaining('5-1-1 Rule Met'), findsOneWidget);
});
```

**Key Technique:** Override providers to inject custom configurations, making tests faster and more controlled.

### Best Practices

1. **Isolate Tests**: Each test should be independent and not rely on other tests
2. **Use setUp/tearDown**: Clean up resources to avoid test pollution
3. **Descriptive Names**: Use clear test names that describe what's being tested
4. **Wait for Animations**: Always use `pumpAndSettle()` after actions
5. **Simulate Real Time**: Use `pump(Duration)` to simulate time passing for timers
6. **Pre-populate Data**: Set up known test data for predictable results
7. **Test Edge Cases**: Test both success and failure scenarios

---

## How to Run a Test

### Method 1: Run Without Video (Faster)

```bash
# Run all integration tests
flutter test integration_test

# Run a specific test
flutter test integration_test/contraction_tracker_e2e_test.dart
```

**When to use:** Quick testing during development, CI/CD pipelines

### Method 2: Run With Video Recording (Our Custom Script)

We have a custom shell script `run_e2e_video.sh` that records the simulator screen while running tests.

#### Basic Usage

```bash
# Run default test (contraction_tracker_e2e_test.dart)
# Video saved to ./test_videos/
./run_e2e_video.sh
```

#### Specify Output Folder

```bash
# Save video to custom folder
./run_e2e_video.sh my_videos
```

#### Run Different Test

```bash
# Run the 5-1-1 rule test
./run_e2e_video.sh test_videos integration_test/contraction_tracker_511_rule_test.dart

# Or use default folder with different test
./run_e2e_video.sh "" integration_test/contraction_tracker_511_rule_test.dart
```

#### Run Multiple Tests

```bash
# Each creates a timestamped video file
./run_e2e_video.sh my_videos integration_test/contraction_tracker_e2e_test.dart
./run_e2e_video.sh my_videos integration_test/contraction_tracker_511_rule_test.dart
```

### How the Script Works

```bash
#!/usr/bin/env bash

# 1. Create output folder
VIDEO_DIR="${1:-test_videos}"
mkdir -p "$VIDEO_DIR"

# 2. Determine which test to run
TEST_PATH="${2:-integration_test/contraction_tracker_e2e_test.dart}"

# 3. Generate timestamped filename
VIDEO_PATH="${VIDEO_DIR}/$(date +%Y%m%d_%H%M%S).mp4"

# 4. Build the app (not recorded)
flutter build ios --simulator --debug --target="$TEST_PATH"

# 5. Start flutter drive in background
flutter drive \
  --driver=integration_test_driver/integration_test.dart \
  --target="$TEST_PATH" \
  --no-build &
DRIVE_PID=$!

# 6. Monitor output and start recording when test begins
# Looks for "flutter: 00:00 +0:" to detect test start
tail -f "$TEMP_LOG" | while IFS= read -r line; do
  if [[ "$line" == *"flutter: 00:00 +0:"* ]]; then
    xcrun simctl io booted recordVideo "$VIDEO_PATH" &
    REC_PID=$!
    break
  fi
done

# 7. Wait for test to complete
wait $DRIVE_PID

# 8. Stop recording
kill -INT $REC_PID
```

**Key Features:**
- ✅ Only records during test execution (not during build)
- ✅ Automatically detects when test starts
- ✅ Creates timestamped videos
- ✅ Works with any integration test file

### Troubleshooting

| Issue | Solution |
|-------|----------|
| Script not executable | Run `chmod +x run_e2e_video.sh` |
| Simulator not running | Start iOS Simulator before running |
| Video not created | Check if test completed successfully |
| Build errors | Run `flutter clean && flutter pub get` |

---

## How to View the Video

### Location

Videos are saved with timestamps in the specified folder:

```
test_videos/
├── 20251125_214212.mp4  # First test run
├── 20251125_214235.mp4  # Second test run
└── 20251125_214259.mp4  # Third test run
```

### Viewing Options

#### Option 1: Finder (macOS)

```bash
# Open the folder in Finder
open test_videos/
```

Then double-click any `.mp4` file to play in QuickTime Player.

#### Option 2: Command Line

```bash
# Play a specific video
open test_videos/20251125_214212.mp4
```

### What You'll See in the Video

The video shows:
1. ✅ App launching on the simulator
2. ✅ All UI interactions (taps, scrolls, text entry)
3. ✅ Screen transitions and animations
4. ✅ Dialogs and popups appearing
5. ✅ Timer counting up
6. ✅ Data appearing in the history table

**Perfect for:**
- 📹 Demonstrating features to stakeholders
- 🐛 Debugging test failures
- 📚 Documentation and training
- ✅ Proof of test coverage

---