#!/bin/sh
# Container entrypoint: keep the session fresh in the background, then run the
# API server in the foreground. No cron needed — a lightweight loop does the
# refresh every REFRESH_INTERVAL seconds (default 3h, same as before).

set -e

REFRESH_INTERVAL="${REFRESH_INTERVAL:-10800}"   # 3 hours

# Background session refresher. Uses the same logic as scripts/refresh_session.py:
# skip if fresh, keep existing session if the profile has no token.
(
  while true; do
    sleep "$REFRESH_INTERVAL"
    python /app/scripts/refresh_session.py >/proc/1/fd/1 2>&1 || true
  done
) &

echo "[entrypoint] starting DeepSeek API Bridge on :${PORT}"
exec python /app/app.py