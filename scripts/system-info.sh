#!/usr/bin/env bash

set -u

# Default health thresholds
DISK_WARNING_THRESHOLD=80
MEMORY_WARNING_THRESHOLD=10

WARNINGS=0

print_section() {
    echo
    echo "========================================"
    echo " $1"
    echo "========================================"
}

command_exists() {
    command -v "$1" >/dev/null 2>&1
}

print_section "LINUX SYSTEM INFORMATION"

echo "Generated: $(date)"

# Operating System
print_section "OPERATING SYSTEM"

if [[ -r /etc/os-release ]]; then
    # shellcheck disable=SC1091
    . /etc/os-release
    echo "OS: ${PRETTY_NAME:-Unknown}"
else
    echo "OS information unavailable"
fi

# System details
print_section "SYSTEM DETAILS"

echo "Hostname: $(hostname)"
echo "Kernel: $(uname -r)"
echo "CPU cores: $(nproc)"

# Memory health
print_section "MEMORY HEALTH"

if command_exists free; then
    MEMORY_TOTAL=$(free -m | awk '/^Mem:/ {print $2}')
    MEMORY_AVAILABLE=$(free -m | awk '/^Mem:/ {print $7}')

    if [[ "$MEMORY_TOTAL" =~ ^[0-9]+$ ]] &&
       [[ "$MEMORY_AVAILABLE" =~ ^[0-9]+$ ]] &&
       (( MEMORY_TOTAL > 0 )); then

        MEMORY_AVAILABLE_PERCENT=$((MEMORY_AVAILABLE * 100 / MEMORY_TOTAL))

        echo "Total memory: ${MEMORY_TOTAL} MB"
        echo "Available memory: ${MEMORY_AVAILABLE} MB"
        echo "Available memory percentage: ${MEMORY_AVAILABLE_PERCENT}%"

        if (( MEMORY_AVAILABLE_PERCENT < MEMORY_WARNING_THRESHOLD )); then
            echo "WARNING: Available memory is below threshold"
            ((WARNINGS+=1))
        else
            echo "Memory status: HEALTHY"
        fi
    else
        echo "WARNING: Could not determine memory statistics"
        ((WARNINGS+=1))
    fi
else
    echo "WARNING: free command unavailable"
    ((WARNINGS+=1))
fi

# Disk health
print_section "DISK HEALTH"

if command_exists df; then
    DISK_USAGE=$(df -P "$HOME" | awk 'NR==2 {gsub(/%/, "", $5); print $5}')

    if [[ "$DISK_USAGE" =~ ^[0-9]+$ ]]; then
        echo "Disk usage: ${DISK_USAGE}%"

        if (( DISK_USAGE >= DISK_WARNING_THRESHOLD )); then
            echo "WARNING: Disk usage is above threshold"
            ((WARNINGS+=1))
        else
            echo "Disk status: HEALTHY"
        fi
    else
        echo "WARNING: Could not determine disk usage"
        ((WARNINGS+=1))
    fi
else
    echo "WARNING: df command unavailable"
    ((WARNINGS+=1))
fi

# Uptime
print_section "SYSTEM UPTIME"

if command_exists uptime; then
    uptime -p
else
    echo "Uptime information unavailable"
fi

# Final result
print_section "SYSTEM HEALTH SUMMARY"

if (( WARNINGS > 0 )); then
    echo "RESULT: WARNING"
    echo "Total warnings: $WARNINGS"
    exit 1
else
    echo "RESULT: HEALTHY"
    echo "No health warnings detected"
    exit 0
fi
