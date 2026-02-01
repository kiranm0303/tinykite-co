#!/usr/bin/env bash
# run_e2e_video_android.sh
# Records a video of any Flutter integration test on an Android device/emulator.
# Usage:
#   ./run_e2e_video_android.sh [output_folder] [test_path]
#   • output_folder – where the .mp4 will be saved (default: my_videos)
#   • test_path    – path to the integration‑test file (default:
#                     integration_test/contraction_tracker_e2e_test.dart)

set -e

# ---------- 1️⃣  Output folder ----------
VIDEO_DIR="${1:-test_videos}"
mkdir -p "$VIDEO_DIR"

# ---------- 2️⃣  Which test to run ----------
TEST_PATH="${2:-integration_test/contraction_tracker_e2e_test.dart}"

# ---------- 3️⃣  Video file ----------
VIDEO_FILENAME="$(date +%Y%m%d_%H%M%S).mp4"
VIDEO_PATH="${VIDEO_DIR}/${VIDEO_FILENAME}"
DEVICE_VIDEO_PATH="/sdcard/temp_recording.mp4"

# ---------- 4️⃣  Build the app (not recorded) ----------
echo "Building app for Android (this may take a minute)..."
flutter build apk --debug --target="$TEST_PATH"

# ---------- 5️⃣  Start flutter drive and monitor output ----------
echo "Launching app and waiting for test to start..."

# Create a temporary file for flutter drive output
TEMP_LOG=$(mktemp)

# Start flutter drive in background, redirecting output to temp file
flutter drive \
  --driver=integration_test_driver/integration_test.dart \
  --target="$TEST_PATH" \
  --no-build > "$TEMP_LOG" 2>&1 &
DRIVE_PID=$!

# Monitor the log file for the test start indicator
echo "Monitoring for test start..."
REC_PID=""
tail -f "$TEMP_LOG" 2>/dev/null | while IFS= read -r line; do
  echo "$line"
  
  # Start recording when we see the test starting (after "Connected to Flutter application")
  if [[ "$line" == *"flutter: 00:00 +0:"* ]] && [[ -z "$REC_PID" ]]; then
    echo "Test started! Beginning screen recording..."
    # Start recording on device
    adb shell screenrecord "$DEVICE_VIDEO_PATH" &
    REC_PID=$!
    echo $REC_PID > /tmp/rec_pid_$$
    break
  fi
done &
TAIL_PID=$!

# ---------- 6️⃣  Wait for test to complete ----------
wait $DRIVE_PID
TEST_EXIT_CODE=$?

# ---------- 7️⃣  Stop the recorder cleanly ----------
echo "Stopping Android screen recording..."
if [ -f /tmp/rec_pid_$$ ]; then
  REC_PID=$(cat /tmp/rec_pid_$$)
  # Send SIGINT to adb to stop recording gracefully
  kill -INT $REC_PID 2>/dev/null || true
  sleep 3 # Wait for video to finalize on device
  
  # Pull the video
  echo "Pulling video from device..."
  adb pull "$DEVICE_VIDEO_PATH" "$VIDEO_PATH"
  
  # Clean up on device
  adb shell rm "$DEVICE_VIDEO_PATH"
  
  rm /tmp/rec_pid_$$
fi

# Clean up
kill $TAIL_PID 2>/dev/null || true
rm -f "$TEMP_LOG"

echo "Video saved to $VIDEO_PATH"
