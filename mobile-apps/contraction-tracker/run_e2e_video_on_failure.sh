#!/usr/bin/env bash
# run_e2e_video_on_failure.sh
# Records video of Flutter integration test and saves ONLY if test fails
# Supports both iOS (macOS) and Android (Linux)
#
# Usage:
#   ./run_e2e_video_on_failure.sh <output_folder> <test_path>
#
# Example:
#   ./run_e2e_video_on_failure.sh failed_videos integration_test/my_test.dart
#
# Exit codes:
#   0 - Test passed (video discarded)
#   1 - Test failed (video saved)
#   2 - Script error (recording failed, etc.)

set -e

# ============================================================================
# CONFIGURATION
# ============================================================================

# Output folder for failed test videos
VIDEO_DIR="${1:-failed_test_videos}"
mkdir -p "$VIDEO_DIR"

# Test file to run
TEST_PATH="${2:-integration_test/contraction_tracker_e2e_test.dart}"

# Extract test name from path for filename
TEST_NAME=$(basename "$TEST_PATH" .dart)
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
VIDEO_FILENAME="${TEST_NAME}_${TIMESTAMP}.mp4"
VIDEO_PATH="${VIDEO_DIR}/${VIDEO_FILENAME}"

# Temporary video path (used during recording)
TEMP_VIDEO_PATH="${VIDEO_DIR}/temp_${VIDEO_FILENAME}"

# ============================================================================
# PLATFORM DETECTION
# ============================================================================

detect_platform() {
  local os_type=$(uname -s)
  
  case "$os_type" in
    Darwin*)
      echo "ios"
      ;;
    Linux*)
      echo "android"
      ;;
    *)
      echo "ERROR: Unsupported platform: $os_type" >&2
      exit 2
      ;;
  esac
}

PLATFORM=$(detect_platform)
echo "Detected platform: $PLATFORM"

# ============================================================================
# RECORDING FUNCTIONS
# ============================================================================

start_recording_ios() {
  echo "Starting iOS simulator recording..."
  
  # Check if simulator is booted
  if ! xcrun simctl list devices | grep -q "Booted"; then
    echo "ERROR: No iOS simulator is currently booted" >&2
    echo "Please start a simulator first" >&2
    exit 2
  fi
  
  # Start recording in background
  xcrun simctl io booted recordVideo "$TEMP_VIDEO_PATH" &
  REC_PID=$!
  
  # Save PID for cleanup
  echo $REC_PID > /tmp/rec_pid_$$
  
  # Give recording a moment to start
  sleep 2
  
  echo "Recording started (PID: $REC_PID)"
}

start_recording_android() {
  echo "Starting Android emulator recording..."
  
  # Check if emulator is running
  if ! adb devices | grep -q "emulator"; then
    echo "ERROR: No Android emulator is currently running" >&2
    echo "Please start an emulator first" >&2
    exit 2
  fi
  
  # Clear any existing recording on device
  adb shell rm -f /sdcard/test_recording.mp4 2>/dev/null || true
  
  # Start recording in background
  # Note: Android screenrecord has a 3-minute limit by default
  # We can extend it with --time-limit parameter if needed
  adb shell screenrecord --verbose /sdcard/test_recording.mp4 &
  REC_PID=$!
  
  # Save PID for cleanup
  echo $REC_PID > /tmp/rec_pid_$$
  
  # Give recording a moment to start
  sleep 2
  
  echo "Recording started (PID: $REC_PID)"
}

stop_recording_ios() {
  echo "Stopping iOS recording..."
  
  if [ -f /tmp/rec_pid_$$ ]; then
    REC_PID=$(cat /tmp/rec_pid_$$)
    
    # Send interrupt signal to stop recording gracefully
    kill -INT $REC_PID 2>/dev/null || true
    
    # Wait for process to finish writing video
    sleep 2
    wait $REC_PID 2>/dev/null || true
    
    rm /tmp/rec_pid_$$
    echo "Recording stopped"
  else
    echo "WARNING: No recording PID found" >&2
  fi
}

stop_recording_android() {
  echo "Stopping Android recording..."
  
  if [ -f /tmp/rec_pid_$$ ]; then
    REC_PID=$(cat /tmp/rec_pid_$$)
    
    # Send interrupt signal to stop recording
    kill -INT $REC_PID 2>/dev/null || true
    
    # Wait for recording to finish
    sleep 2
    wait $REC_PID 2>/dev/null || true
    
    # Pull video from device
    echo "Pulling video from device..."
    adb pull /sdcard/test_recording.mp4 "$TEMP_VIDEO_PATH"
    
    # Clean up device
    adb shell rm -f /sdcard/test_recording.mp4
    
    rm /tmp/rec_pid_$$
    echo "Recording stopped and pulled from device"
  else
    echo "WARNING: No recording PID found" >&2
  fi
}

# ============================================================================
# MAIN EXECUTION
# ============================================================================

echo "========================================="
echo "E2E Test with Failure Video Recording"
echo "========================================="
echo "Platform: $PLATFORM"
echo "Test: $TEST_PATH"
echo "Video output: $VIDEO_DIR"
echo "========================================="

# Build the app first (not recorded)
echo ""
echo "Building app (this may take a minute)..."
if [ "$PLATFORM" = "ios" ]; then
  flutter build ios --simulator --debug --target="$TEST_PATH"
elif [ "$PLATFORM" = "android" ]; then
  flutter build apk --debug --target="$TEST_PATH"
fi

echo ""
echo "Build complete. Starting test with video recording..."
echo ""

# Start recording based on platform
if [ "$PLATFORM" = "ios" ]; then
  start_recording_ios
elif [ "$PLATFORM" = "android" ]; then
  start_recording_android
fi

# Run the test and capture exit code
echo "Running test..."
set +e  # Don't exit on test failure
if [ "$PLATFORM" = "ios" ]; then
  flutter drive \
    --driver=integration_test_driver/integration_test.dart \
    --target="$TEST_PATH" \
    --no-build
elif [ "$PLATFORM" = "android" ]; then
  flutter drive \
    --driver=integration_test_driver/integration_test.dart \
    --target="$TEST_PATH" \
    --no-build
fi
TEST_EXIT_CODE=$?
set -e

echo ""
echo "Test completed with exit code: $TEST_EXIT_CODE"

# Stop recording based on platform
if [ "$PLATFORM" = "ios" ]; then
  stop_recording_ios
elif [ "$PLATFORM" = "android" ]; then
  stop_recording_android
fi

# ============================================================================
# CONDITIONAL VIDEO SAVE
# ============================================================================

echo ""
if [ $TEST_EXIT_CODE -ne 0 ]; then
  # Test failed - keep the video
  mv "$TEMP_VIDEO_PATH" "$VIDEO_PATH"
  echo "❌ TEST FAILED - Video saved to: $VIDEO_PATH"
  echo ""
  echo "To view the video:"
  echo "  open $VIDEO_PATH"
  exit 1
else
  # Test passed - discard the video
  rm -f "$TEMP_VIDEO_PATH"
  echo "✅ TEST PASSED - Video discarded (no failure to debug)"
  exit 0
fi
