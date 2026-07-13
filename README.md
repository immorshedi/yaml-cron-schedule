# yaml-cron-schedule

Lightweight cron job orchestrator driven by a single YAML file. Add jobs by creating a folder and editing one file.

## How it works

```
schedules.yaml        → single source of truth
        ↓
generate-crontab.sh   → converts YAML to crontab at startup
        ↓
cron daemon           → runs the generated crontab
        ↓
run-job.sh            → executes each job with logging
        ↓
jobs/<name>/run.sh    → your actual script
```

## Quick start

```bash
docker build -t scheduler .
docker run --rm scheduler
```

## Add a new job

1. Create `jobs/my-job/run.sh`:

```bash
#!/usr/bin/env bash
set -Eeuo pipefail
echo "my job ran at $(date)"
```

2. Add to `schedules.yaml`:

```yaml
jobs:
  my-job:
    schedule: "*/30 * * * *"
    command: jobs/my-job/run.sh
    enabled: true
```

3. Rebuild and run.

## Cron schedule reference

| Expression | Runs |
|------------|------|
| `* * * * *` | every minute |
| `*/5 * * * *` | every 5 minutes |
| `0 * * * *` | every hour |
| `0 2 * * *` | daily at 2am |
| `0 0 * * 0` | weekly on sunday |

## Environment variables

| Variable | Default | Description |
|----------|---------|-------------|
| `LOG_DIR` | `/app/logs` | where job logs are stored |
| `LOG_FORMAT` | `text` | `text` or `json` |
| `TZ` | `UTC` | container timezone |

## Logs

- `logs/cron.log` — one line per execution (timestamp, status, duration)
- `logs/<job>_<timestamp>.log` — full output of each job run

## Disable a job

Set `enabled: false` in `schedules.yaml`. The cron entry gets commented out automatically.

## Project structure

```
├── Dockerfile
├── compose.yaml
├── schedules.yaml          # edit this to add/remove jobs
├── entrypoint.sh
├── generate-crontab.sh
├── scripts/
│   └── run-job.sh
└── jobs/
    ├── hello-test/
    │   └── run.sh
    └── backup-db/
        └── run.sh
```
