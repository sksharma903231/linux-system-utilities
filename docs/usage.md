# Usage Guide

Run commands from the repository root unless a different working directory is explicitly shown.

## 1. System Information

```bash
./scripts/system-info.sh
```

Displays the operating system, hostname, kernel, CPU count, memory availability, home-directory disk usage, and uptime.

Health thresholds:
- Available memory below 10% produces a warning.
- Home-directory disk usage at 80% or higher produces a warning.

Exit code: `0` when no warnings are detected; `1` when one or more warnings are detected.

## 2. Application Log Analyser

```bash
./scripts/log-analyser.sh samples/application.log
```

Counts INFO, WARN, and ERROR entries and prints the matching ERROR lines.

The current parser expects whitespace-separated records with:
- Field 1: date
- Field 2: time
- Field 3: severity (`INFO`, `WARN`, or `ERROR`)
- Remaining fields: message

Input validation:
- Missing argument, missing file, unreadable file, or empty file returns exit code `2`.
- A successful analysis returns exit code `0`.

## 3. Test Command Runner

```bash
./scripts/test-runner.sh echo "Automation test passed"
./scripts/test-runner.sh bash -c 'exit 7'
```

Runs the supplied executable and arguments, captures both standard output and standard error, and propagates the command's exit code.

Reports are written to `reports/` in the repository by default. Override the destination with `REPORT_DIR`:

```bash
REPORT_DIR=/tmp/test-reports ./scripts/test-runner.sh echo "Hello"
```

Missing command arguments return exit code `2`. A command's own exit code is returned unchanged.

## 4. Process Monitor

```bash
./scripts/process-check.sh bash
```

Checks whether a process with the exact supplied name is running. When found, it prints matching process IDs and details for one process.

- Running process: exit code `0`.
- Process not found: exit code `1`.
- Missing or extra arguments: exit code `2`.

The check uses exact process-name matching, not substring matching.

## 5. Automated Validation

```bash
./tests/test-utilities.sh
shellcheck scripts/*.sh tests/*.sh
```

The test suite covers system information output, log counts and invalid log inputs, test-runner success/failure/report capture, and process detection/input validation.

GitHub Actions runs Bash syntax checks, ShellCheck, and the automated test suite on pushes to `main` and pull requests targeting `main`.
