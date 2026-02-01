#!/usr/bin/env bash
# run_e2e_video.sh
# Records a video of any Flutter integration test on an iOS simulator.
# Usage:
#   ./run_e2e_video.sh [output_folder] [test_path]
#   • output_folder – where the .mp4 will be saved (default: test_videos)
#   • test_path    – path to the integration‑test file (default:
#                     integration_test/contraction_tracker_e2e_test.dart)

set -e

# ---------- 1️⃣  Output folder ----------
VIDEO_DIR="${1:-test_videos}"
mkdir -p "$VIDEO_DIR"

# ---------- 2️⃣  Which test to run ----------
# If the user supplies a second argument, use it; otherwise use the default.
TEST_PATH="${2:-integration_test/contraction_tracker_e2e_test.dart}"

# ---------- 3️⃣  Video file ----------
VIDEO_PATH="${VIDEO_DIR}/$(date +%Y%m%d_%H%M%S).mp4"

# ---------- 4️⃣  Build the app (not recorded) ----------
echo "Building app for simulator (this may take a minute)..."
flutter build ios --simulator --debug --target="$TEST_PATH"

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
    xcrun simctl io booted recordVideo "$VIDEO_PATH" &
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
echo "Stopping simulator screen recording..."
if [ -f /tmp/rec_pid_$$ ]; then
  REC_PID=$(cat /tmp/rec_pid_$$)
  kill -INT $REC_PID 2>/dev/null || true
  sleep 1
  wait $REC_PID 2>/dev/null || true
  rm /tmp/rec_pid_$$
fi

# Clean up
kill $TAIL_PID 2>/dev/null || true
rm -f "$TEMP_LOG"

echo "Video saved to $VIDEO_PATH"




# Save the file (overwrite the existing one) and make sure it’s executable:

# bash
# chmod +x run_e2e_video.sh
# 2. Running a single test (the one you already used)
# bash
# ./run_e2e_video.sh               # → saves to ./test_videos/
# # or
# ./run_e2e_video.sh my_videos     # → saves to ./my_videos/
# 3. Running any other integration test
# Assume you have another test at integration_test/login_flow_e2e_test.dart.

# bash
# # Save video in the default folder
# ./run_e2e_video.sh "" integration_test/login_flow_e2e_test.dart

# # Or specify a custom folder as well
# ./run_e2e_video.sh my_videos integration_test/login_flow_e2e_test.dart
# The empty string ("") tells the script to keep the default output folder while still providing the second argument.

# 4. Running several tests in a row
# You can simply call the script repeatedly; each invocation creates a timestamped video file, so you’ll end up with a separate 
# .mp4
#  for every test run.

# bash
# ./run_e2e_video.sh my_videos integration_test/contraction_tracker_e2e_test.dart
# ./run_e2e_video.sh my_videos integration_test/contraction_tracker_511_rule_test.dart
# All three videos will appear in my_videos/ with names like:

# 20251125_214212.mp4
# 20251125_214235.mp4
# 20251125_214259.mp4