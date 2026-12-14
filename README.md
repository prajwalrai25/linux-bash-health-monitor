# Linux Application Health Monitor

A lightweight application health-monitoring project built using Bash and Python. It checks application process availability, disk usage, memory usage, and HTTP health endpoint availability.

## Project Features

- **Process monitoring:** Checks whether the specified application process is running.
- **Disk monitoring:** Monitors root filesystem usage and reports a warning when usage reaches 80%.
- **Memory monitoring:** Checks memory utilization and reports a warning when usage reaches 85%.
- **HTTP health check:** Uses `curl` to verify the application health endpoint. Expects HTTP 200, with a five-second timeout.
- **Logging:** Records timestamped INFO and ERROR messages.
- **Exit status:** Returns 0 when all checks pass and 1 when any check fails.

## Project Structure

```text
health-monitor/
├── .gitignore
├── README.md
├── health-monitor.sh
├── health_server.py
└── logs/
    └── health_monitor.log
```

Note: The logs directory is generated at runtime and is excluded from Git.

## Prerequisites

- Linux or WSL Ubuntu
- Bash
- Python 3
- curl
- Standard Linux utilities: `pgrep`, `df`, `free`, and `awk`

## Setup and Execution

### 1. Start the test health server

```bash
python3 health_server.py
```

The server listens on `127.0.0.1:5000`.

### 2. Verify the health endpoint

Open another terminal and run:

```bash
curl http://127.0.0.1:5000/health
```

Expected response:

```text
OK
```

### 3. Run the health monitor

```bash
./health-monitor.sh python3 http://127.0.0.1:5000/health
```

### 4. View monitoring logs

```bash
cat logs/health_monitor.log
```

## Example Monitoring Output

```text
[INFO] Starting application health monitoring
[INFO] Application process: python3
[INFO] Health URL: http://127.0.0.1:5000/health
[INFO] Process 'python3' is running
[INFO] Disk usage is below threshold
[INFO] Memory usage is below threshold
[INFO] HTTP health check passed (status: 200)
[INFO] Overall application health: HEALTHY
```

The actual output includes timestamps and measured disk and memory percentages.

## Failure Handling

The monitor reports an unhealthy status if:

- The specified process is not running.
- Disk usage reaches or exceeds 80%.
- Memory usage reaches or exceeds 85%.
- The HTTP endpoint does not return status 200 or the request fails.

## Exit Codes

| Exit Code | Meaning |
|---|---|
| 0 | All health checks passed |
| 1 | One or more health checks failed |

These exit codes can be used by automation tools and CI/CD pipelines
to determine the health-monitoring result.

## Technologies Used

- Linux / Ubuntu
- Bash scripting
- Python 3 standard library
- curl
- Git and GitHub

## Learning Outcomes

- Linux process and resource monitoring
- Bash functions and conditional logic
- Exit codes and error handling
- HTTP health checks
- Log management
- Git version control

## Future Improvements

- Configurable monitoring thresholds
- Continuous monitoring with scheduling
- Email or messaging alerts
- Support for multiple application endpoints
