#!/bin/bash
# Wrapper for the scheduled support-inbox-agent run.
# Caps each run at 20 minutes so a hang can never block future runs.

TIMEOUT_SECONDS=1200
KILL_GRACE_SECONDS=30

claude -p "/support-inbox-agent" &
CLAUDE_PID=$!

(
    sleep "$TIMEOUT_SECONDS"
    if kill -0 "$CLAUDE_PID" 2>/dev/null; then
        echo "[wrapper] timeout after ${TIMEOUT_SECONDS}s, sending SIGTERM to $CLAUDE_PID" >&2
        kill "$CLAUDE_PID"
        sleep "$KILL_GRACE_SECONDS"
        if kill -0 "$CLAUDE_PID" 2>/dev/null; then
            echo "[wrapper] still alive, sending SIGKILL to $CLAUDE_PID" >&2
            kill -9 "$CLAUDE_PID"
        fi
    fi
) &
WATCHER_PID=$!

wait "$CLAUDE_PID"
EXIT_CODE=$?

kill "$WATCHER_PID" 2>/dev/null
wait "$WATCHER_PID" 2>/dev/null

exit "$EXIT_CODE"
