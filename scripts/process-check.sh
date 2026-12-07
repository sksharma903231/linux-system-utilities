#!/usr/bin/env bash

set -u

if [[ $# -ne 1 ]]; then
    echo "Usage: $0 <process-name>"
    exit 2
fi

PROCESS_NAME="$1"

if ! command -v pgrep >/dev/null 2>&1; then
    echo "ERROR: pgrep command is unavailable"
    exit 2
fi

PIDS=$(pgrep -x "$PROCESS_NAME" || true)

echo "======================================"
echo "           PROCESS MONITOR"
echo "======================================"

echo "Process: $PROCESS_NAME"

if [[ -n "$PIDS" ]]; then
    echo "Status: RUNNING"
    echo "Process IDs:"
    echo "$PIDS"

    echo
    ps -p "$(echo "$PIDS" | head -n 1)" -o pid,ppid,stat,%cpu,%mem,comm
    exit 0
else
    echo "Status: NOT RUNNING"
    exit 1
fi

