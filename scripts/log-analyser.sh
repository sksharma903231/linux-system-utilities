
#!/usr/bin/env bash

set -u

# Validate input
if [[ $# -ne 1 ]]; then
    echo "Usage: $0 <log-file>"
    exit 2
fi

LOG_FILE="$1"

if [[ ! -f "$LOG_FILE" ]]; then
    echo "ERROR: File does not exist: $LOG_FILE"
    exit 2
fi

if [[ ! -r "$LOG_FILE" ]]; then
    echo "ERROR: File is not readable: $LOG_FILE"
    exit 2
fi

if [[ ! -s "$LOG_FILE" ]]; then
    echo "ERROR: Log file is empty: $LOG_FILE"
    exit 2
fi

echo "======================================"
echo "         APPLICATION LOG ANALYSER"
echo "======================================"

echo "File: $LOG_FILE"
echo "Total lines: $(wc -l < "$LOG_FILE")"

echo
echo "LOG SUMMARY"
echo "--------------------------------------"

awk '
{
    if ($3 == "INFO") info++
    else if ($3 == "WARN") warn++
    else if ($3 == "ERROR") error++
}
END {
    printf "INFO messages : %d\n", info
    printf "WARN messages : %d\n", warn
    printf "ERROR messages: %d\n", error
}
' "$LOG_FILE"

echo
echo "ERROR DETAILS"
echo "--------------------------------------"

awk '$3 == "ERROR" { print }' "$LOG_FILE"

echo
echo "Log analysis completed successfully."

exit 0
