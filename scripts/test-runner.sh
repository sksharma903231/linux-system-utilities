
#!/usr/bin/env bash

set -u

# Validate input
if [[ $# -lt 1 ]]; then
    echo "Usage: $0 <command> [arguments...]"
    exit 2
fi

# Create report directory
REPORT_DIR="reports"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
REPORT_FILE="$REPORT_DIR/test-run-$TIMESTAMP.log"

mkdir -p "$REPORT_DIR"

echo "======================================"
echo "             TEST RUNNER"
echo "======================================"

echo "Command: $*"
echo "Started: $(date)"

echo
echo "Executing test command..."

# Execute command and capture output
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
