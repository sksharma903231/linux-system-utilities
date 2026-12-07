#!/usr/bin/env bash

set -u

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEMP_DIR=$(mktemp -d)

PASSED=0
FAILED=0

# Invoked indirectly through the EXIT trap.
# shellcheck disable=SC2329
cleanup() {
    rm -rf "$TEMP_DIR"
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

    if grep -Fq "$expected" <<< "$output"; then
        pass "$test_name"
    else
        fail "$test_name"
    fi
}

echo "======================================"
echo "       LINUX UTILITIES TEST SUITE"
echo "======================================"

# 1. System information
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

# 2. Log analyser
OUTPUT=$("$PROJECT_DIR/scripts/log-analyser.sh" \
    "$PROJECT_DIR/samples/application.log" 2>&1)
STATUS=$?

if [[ "$STATUS" -eq 0 ]]; then
    assert_contains "$OUTPUT" "Total lines: 6" \
        "Log analyser counts total lines"
    assert_contains "$OUTPUT" "INFO messages : 3" \
        "Log analyser counts INFO entries"
    assert_contains "$OUTPUT" "WARN messages : 1" \
        "Log analyser counts WARN entries"
    assert_contains "$OUTPUT" "ERROR messages: 2" \
        "Log analyser counts ERROR entries"
else
    fail "Log analyser execution"
fi

# 3. Log analyser - missing argument
"$PROJECT_DIR/scripts/log-analyser.sh" \
    > "$TEMP_DIR/log-output.txt" 2>&1
STATUS=$?

if [[ "$STATUS" -eq 2 ]]; then
    pass "Log analyser validates missing input"
else
    fail "Log analyser missing input validation"
fi

# 4. Test runner - successful command
"$PROJECT_DIR/scripts/test-runner.sh" \
    echo "Automated test passed" \
    > "$TEMP_DIR/runner-success.txt" 2>&1
STATUS=$?

if [[ "$STATUS" -eq 0 ]]; then
    pass "Test runner handles successful command"
else
    fail "Test runner handles successful command"
fi

# 5. Test runner - failed command
"$PROJECT_DIR/scripts/test-runner.sh" \
    bash -c 'exit 7' \
    > "$TEMP_DIR/runner-failure.txt" 2>&1
STATUS=$?

if [[ "$STATUS" -eq 7 ]]; then
    pass "Test runner propagates command failure"
else
    fail "Test runner propagates command failure"
fi

# 6. Process monitor - running process
OUTPUT=$("$PROJECT_DIR/scripts/process-check.sh" bash 2>&1)
STATUS=$?

if [[ "$STATUS" -eq 0 ]]; then
    assert_contains "$OUTPUT" "Status: RUNNING" \
        "Process monitor detects running process"
else
    fail "Process monitor detects running process"
fi

# 7. Process monitor - nonexistent process
"$PROJECT_DIR/scripts/process-check.sh" \
    process_that_does_not_exist \
    > "$TEMP_DIR/process-output.txt" 2>&1
STATUS=$?

if [[ "$STATUS" -eq 1 ]]; then
    pass "Process monitor detects absent process"
else
    fail "Process monitor detects absent process"
fi

# 8. Process monitor - missing argument
"$PROJECT_DIR/scripts/process-check.sh" \
    > "$TEMP_DIR/process-invalid.txt" 2>&1
STATUS=$?

if [[ "$STATUS" -eq 2 ]]; then
    pass "Process monitor validates missing input"
else
    fail "Process monitor validates missing input"
fi

# Final summary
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
