#!/usr/bin/env bash

set -u

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

# Validate input.
if [[ $# -lt 1 ]]; then
    echo "Usage: $0 <command> [arguments...]"
    exit 2
fi

# Use a stable project report directory unless overridden.
REPORT_DIR="${REPORT_DIR:-$PROJECT_DIR/reports}"

if ! mkdir -p -- "$REPORT_DIR"; then
    echo "ERROR: Could not create report directory: $REPORT_DIR" >&2
    exit 2
fi

TIMESTAMP=$(date +%Y%m%d_%H%M%S)
REPORT_FILE=$(mktemp "$REPORT_DIR/test-run-$TIMESTAMP-XXXXXX.log") || {
    echo "ERROR: Could not create test report in: $REPORT_DIR" >&2
    exit 2
}

echo "======================================"
echo "             TEST RUNNER"
echo "======================================"

printf 'Command:'
printf ' %q' "$@"
printf '\n'
echo "Started: $(date)"

echo
echo "Executing test command..."

# Capture both output streams and preserve the command's exit code.
"$@" > "$REPORT_FILE" 2>&1
TEST_EXIT_CODE=$?

echo
echo "Finished: $(date)"
echo "Exit code: $TEST_EXIT_CODE"
echo "Report: $REPORT_FILE"

if [[ "$TEST_EXIT_CODE" -eq 0 ]]; then
    echo "RESULT: PASSED"
else
    echo "RESULT: FAILED"
fi

exit "$TEST_EXIT_CODE"
