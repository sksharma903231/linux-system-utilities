# Linux System Utilities

[![Linux Utilities CI](https://github.com/sksharma903231/linux-system-utilities/actions/workflows/ci.yml/badge.svg)](https://github.com/sksharma903231/linux-system-utilities/actions/workflows/ci.yml)

A set of reusable Bash utilities for Linux system checks, application log analysis, command-based test execution, and process monitoring. The repository includes automated tests, ShellCheck validation, and a GitHub Actions workflow.

## Features

- **System information and health checks** — reports OS, hostname, kernel, CPU count, memory availability, disk usage, and uptime. Warns when available memory falls below 10% or home-directory disk usage reaches 80%.
- **Application log analysis** — counts INFO, WARN, and ERROR records and prints error entries from a structured log file.
- **Test command runner** — executes a command with its arguments, captures standard output and error in a uniquely named report, and returns the command's exit code.
- **Process monitor** — checks for an exact process name and displays process details when found.
- **Automated validation** — exercises utility behaviour and input validation; ShellCheck and Bash syntax checks run in CI.

## Repository Structure

```text
linux-system-utilities/
├── .github/
│   └── workflows/
│       └── ci.yml
├── docs/
│   └── usage.md
├── samples/
│   └── application.log
├── scripts/
│   ├── log-analyser.sh
│   ├── process-check.sh
│   ├── system-info.sh
│   └── test-runner.sh
├── tests/
│   └── test-utilities.sh
├── .gitignore
└── README.md
```

## Requirements

- Linux
- Bash
- Standard GNU/Linux utilities used by the scripts: `awk`, `df`, `free`, `grep`, `head`, `hostname`, `nproc`, `pgrep`, `ps`, `uname`, and `uptime`
- ShellCheck for local static analysis (optional; installed in CI)

On Ubuntu, the process utilities are provided by `procps`; most other commands are available in a standard installation.

## Quick Start

Clone the repository and enter its directory:

```bash
git clone https://github.com/sksharma903231/linux-system-utilities.git
cd linux-system-utilities
```

Make scripts executable if your checkout does not preserve executable permissions:

```bash
chmod +x scripts/*.sh tests/*.sh
```

Run the utilities:

```bash
./scripts/system-info.sh
./scripts/log-analyser.sh samples/application.log
./scripts/test-runner.sh echo "Automation test passed"
./scripts/process-check.sh bash
```

The test runner stores reports in the repository's `reports/` directory by default. Set `REPORT_DIR` to choose another location:

```bash
REPORT_DIR=/tmp/utility-reports ./scripts/test-runner.sh echo "Custom report location"
```

Generated reports are ignored by Git.

## Run Tests and Static Analysis

Run the automated test suite:

```bash
./tests/test-utilities.sh
```

Check Bash syntax and run ShellCheck:

```bash
for file in scripts/*.sh tests/*.sh; do
    bash -n "$file" || exit 1
done

shellcheck scripts/*.sh tests/*.sh
```

GitHub Actions runs these checks on pushes to `main` and pull requests targeting `main`.

## Exit Codes

| Code | Meaning |
|---|---|
| `0` | Successful execution; for system checks, no health warnings |
| `1` | System health warning, test command failure, or process not found |
| `2` | Invalid arguments or missing/unusable log input |
| Other command exit code | The test runner propagates the executed command's exit code |

## Implementation Notes and Limitations

- The log analyser expects each record to have a date as field 1, time as field 2, and severity (`INFO`, `WARN`, or `ERROR`) as field 3. Different log formats need an adjusted parser.
- Process matching uses `pgrep -x`, so the supplied name must match the process name exactly; it is not a substring search.
- System health thresholds are fixed in the script: disk usage warning at 80% or higher and available memory warning below 10%.
- These scripts are lightweight operational utilities, not a replacement for a full monitoring platform or a test management framework.

See [docs/usage.md](docs/usage.md) for command examples and behaviour details.
