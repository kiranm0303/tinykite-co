#!/usr/bin/env bash
# run_all_e2e_tests.sh
# Discovers and runs all integration tests with video recording on failure
#
# Usage:
#   ./run_all_e2e_tests.sh [output_folder]
#
# Example:
#   ./run_all_e2e_tests.sh ci_failed_videos
#
# Exit codes:
#   0 - All tests passed
#   1 - One or more tests failed

set -e

# ============================================================================
# CONFIGURATION
# ============================================================================

VIDEO_DIR="${1:-failed_test_videos}"
mkdir -p "$VIDEO_DIR"

INTEGRATION_TEST_DIR="integration_test"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# ============================================================================
# TEST DISCOVERY
# ============================================================================

echo "========================================="
echo "E2E Test Suite Runner"
echo "========================================="
echo "Discovering tests in $INTEGRATION_TEST_DIR..."
echo ""

# Find all *_test.dart files in integration_test directory
TEST_FILES=$(find "$INTEGRATION_TEST_DIR" -name "*_test.dart" -type f | sort)

if [ -z "$TEST_FILES" ]; then
  echo "ERROR: No test files found in $INTEGRATION_TEST_DIR" >&2
  exit 1
fi

# Count tests
TEST_COUNT=$(echo "$TEST_FILES" | wc -l | tr -d ' ')
echo "Found $TEST_COUNT test file(s):"
echo "$TEST_FILES" | sed 's/^/  - /'
echo ""

# ============================================================================
# RUN TESTS
# ============================================================================

PASSED_TESTS=()
FAILED_TESTS=()
FAILED_VIDEOS=()

TEST_NUM=0

for TEST_FILE in $TEST_FILES; do
  TEST_NUM=$((TEST_NUM + 1))
  TEST_NAME=$(basename "$TEST_FILE" .dart)
  
  echo "========================================="
  echo "[$TEST_NUM/$TEST_COUNT] Running: $TEST_NAME"
  echo "========================================="
  
  # Run test with video recording
  set +e  # Don't exit on test failure
  ./run_e2e_video_on_failure.sh "$VIDEO_DIR" "$TEST_FILE"
  EXIT_CODE=$?
  set -e
  
  echo ""
  
  if [ $EXIT_CODE -eq 0 ]; then
    PASSED_TESTS+=("$TEST_NAME")
    echo -e "${GREEN}✅ PASSED${NC}: $TEST_NAME"
  else
    FAILED_TESTS+=("$TEST_NAME")
    
    # Find the video file that was just created
    LATEST_VIDEO=$(ls -t "$VIDEO_DIR"/${TEST_NAME}_*.mp4 2>/dev/null | head -1)
    if [ -n "$LATEST_VIDEO" ]; then
      FAILED_VIDEOS+=("$LATEST_VIDEO")
    fi
    
    echo -e "${RED}❌ FAILED${NC}: $TEST_NAME"
  fi
  
  echo ""
done

# ============================================================================
# SUMMARY
# ============================================================================

echo "========================================="
echo "Test Suite Summary"
echo "========================================="
echo "Total tests: $TEST_COUNT"
echo -e "${GREEN}Passed: ${#PASSED_TESTS[@]}${NC}"
echo -e "${RED}Failed: ${#FAILED_TESTS[@]}${NC}"
echo ""

if [ ${#PASSED_TESTS[@]} -gt 0 ]; then
  echo "Passed tests:"
  for test in "${PASSED_TESTS[@]}"; do
    echo -e "  ${GREEN}✅${NC} $test"
  done
  echo ""
fi

if [ ${#FAILED_TESTS[@]} -gt 0 ]; then
  echo "Failed tests:"
  for test in "${FAILED_TESTS[@]}"; do
    echo -e "  ${RED}❌${NC} $test"
  done
  echo ""
  
  echo "Failed test videos:"
  for video in "${FAILED_VIDEOS[@]}"; do
    echo "  📹 $video"
  done
  echo ""
  
  echo -e "${YELLOW}Videos are available in: $VIDEO_DIR${NC}"
  echo ""
  
  exit 1
else
  echo -e "${GREEN}🎉 All tests passed! No failure videos recorded.${NC}"
  exit 0
fi
