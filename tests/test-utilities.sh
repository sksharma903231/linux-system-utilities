#!/usr/bin/env bash

set -u

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
TEMP_DIR=$(mktemp -d) || {
    echo "ERROR: Could not create temporary test directory" >&2
    exit 2
}

PASSED=0
FAILED=0
SLEEP_PID=""

# Cleanup is invoked indirectly by the EXIT trap.
# shellcheck disable=SC2329
cleanup() {
    if [[ -n "$SLEEP_PID" ]]; then
        kill "$SLEEP_PID" 2>/dev/null || true
        wait "$SLEEP_PID" 2>/dev/null || true
    fi
    rm -rf -- "$TEMP_DIR"
}
trap cleanup EXIT

pass() {
    echo "PASS: $1"
    ((PASSED+=1))
}

fail() {
    echo "FAIL: $1"
    ((FAILED+=1))
}

assert_contains() {
    local output="$1"
    local expected="$2"
    local test_name="$3"

    if grep -Fq -- "$expected" <<< "$output"; then
        pass "$test_name"
    else
        fail "$test_name"
    fi
}

assert_exit_code() {
    local actual="$1"
    local expected="$2"
    local test_name="$3"

    if [[ "$actual" -eq "$expected" ]]; then
        pass "$test_name"
    else
        fail "$test_name (expected $expected, got $actual)"
    fi
}

echo "======================================"
echo "       LINUX UTILITIES TEST SUITE"
echo "======================================"

# 1-2. System information
OUTPUT=$("$PROJECT_DIR/scripts/system-info.sh" 2>&1)
STATUS=$?

assert_contains "$OUTPUT" "LINUX SYSTEM INFORMATION" \
    "System information output generated"

if [[ "$STATUS" -eq 0 ]]; then
    assert_contains "$OUTPUT" "RESULT: HEALTHY" \
        "System reports healthy status"
elif [[ "$STATUS" -eq 1 ]]; then
    assert_contains "$OUTPUT" "RESULT: WARNING" \
        "System reports health warnings"
else
    fail "System information returned unexpected exit code: $STATUS"
fi

# 3-6. Log analyser: expected counts and input validation.
OUTPUT=$("$PROJECT_DIR/scripts/log-analyser.sh" \
    "$PROJECT_DIR/samples/application.log" 2>&1)
STATUS=$?

assert_exit_code "$STATUS" 0 "Log analyser processes sample log"

if [[ "$STATUS" -eq 0 ]]; then
    assert_contains "$OUTPUT" "Total lines: 6" \
        "Log analyser counts total lines"
    assert_contains "$OUTPUT" "INFO messages : 3" \
        "Log analyser counts INFO entries"
    assert_contains "$OUTPUT" "WARN messages : 1" \
        "Log analyser counts WARN entries"
    assert_contains "$OUTPUT" "ERROR messages: 2" \
        "Log analyser counts ERROR entries"
fi

"$PROJECT_DIR/scripts/log-analyser.sh" \
    > "$TEMP_DIR/log-missing-argument.txt" 2>&1
assert_exit_code "$?" 2 "Log analyser rejects missing argument"

"$PROJECT_DIR/scripts/log-analyser.sh" \
    "$TEMP_DIR/no-such-log-file.log" \
    > "$TEMP_DIR/log-missing-file.txt" 2>&1
assert_exit_code "$?" 2 "Log analyser rejects missing file"

: > "$TEMP_DIR/empty.log"
"$PROJECT_DIR/scripts/log-analyser.sh" "$TEMP_DIR/empty.log" \
    > "$TEMP_DIR/log-empty-file.txt" 2>&1
assert_exit_code "$?" 2 "Log analyser rejects empty file"

# 7-11. Test runner: success, report capture, failure, and invalid input.
REPORT_DIR="$TEMP_DIR/success-reports" \
    "$PROJECT_DIR/scripts/test-runner.sh" \
    printf '%s\\n' "Automation test passed" \
    > "$TEMP_DIR/runner-success.txt" 2>&1
STATUS=$?

assert_exit_code "$STATUS" 0 "Test runner handles successful command"

SUCCESS_REPORT=$(find "$TEMP_DIR/success-reports" -maxdepth 1 \
    -type f -name '*.log' -print -quit)

if [[ -n "$SUCCESS_REPORT" && -f "$SUCCESS_REPORT" ]]; then
    if grep -Fq "Automation test passed" "$SUCCESS_REPORT"; then
        pass "Test runner captures command output in report"
    else
        fail "Test runner report is missing command output"
    fi
else
    fail "Test runner creates a report file"
fi

REPORT_DIR="$TEMP_DIR/failure-reports" \
    "$PROJECT_DIR/scripts/test-runner.sh" bash -c 'exit 7' \
    > "$TEMP_DIR/runner-failure.txt" 2>&1
assert_exit_code "$?" 7 "Test runner propagates command failure"

"$PROJECT_DIR/scripts/test-runner.sh" \
    > "$TEMP_DIR/runner-missing-argument.txt" 2>&1
assert_exit_code "$?" 2 "Test runner rejects missing command"

REPORT_DIR="$TEMP_DIR/missing-command-reports" \
    "$PROJECT_DIR/scripts/test-runner.sh" \
    command_that_does_not_exist_987654 \
    > "$TEMP_DIR/runner-missing-command.txt" 2>&1
assert_exit_code "$?" 127 "Test runner reports command-not-found exit code"

# 12-14. Process monitor: start a known process for deterministic detection.
sleep 30 &
SLEEP_PID=$!
OUTPUT=$("$PROJECT_DIR/scripts/process-check.sh" sleep 2>&1)
STATUS=$?

if [[ "$STATUS" -eq 0 ]]; then
    assert_contains "$OUTPUT" "Status: RUNNING" \
        "Process monitor detects running process"
else
    fail "Process monitor detects running process"
fi

kill "$SLEEP_PID" 2>/dev/null || true
wait "$SLEEP_PID" 2>/dev/null || true
SLEEP_PID=""

"$PROJECT_DIR/scripts/process-check.sh" \
    definitely_missing_process_987654 \
    > "$TEMP_DIR/process-absent.txt" 2>&1
assert_exit_code "$?" 1 "Process monitor detects absent process"

"$PROJECT_DIR/scripts/process-check.sh" \
    > "$TEMP_DIR/process-missing-argument.txt" 2>&1
assert_exit_code "$?" 2 "Process monitor rejects missing argument"

"$PROJECT_DIR/scripts/process-check.sh" sleep extra \
    > "$TEMP_DIR/process-extra-argument.txt" 2>&1
assert_exit_code "$?" 2 "Process monitor rejects extra arguments"

# Final summary.
echo
echo "======================================"
echo "             TEST SUMMARY"
echo "======================================"
echo "Passed: $PASSED"
echo "Failed: $FAILED"

if [[ "$FAILED" -gt 0 ]]; then
    echo "TEST SUITE FAILED"
    exit 1
fi

echo "ALL TESTS PASSED"
exit 0
