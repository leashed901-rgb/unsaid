#!/usr/bin/env bash
# dev-watchdog.sh — keeps next dev alive on the memory-starved sandbox.
# - caps Node V8 heap so Turbopack GCs instead of OOM-ing the 4GB box
# - polls port 3000 every 4s; if down, kills stragglers and restarts
# - preserves .next disk cache so post-restart recompiles are fast
cd /home/z/my-project || exit 1
LOG=/home/z/my-project/dev.log
export NODE_OPTIONS="--max-old-space-size=1280"

while true; do
  if ! ss -tlnp 2>/dev/null | grep -q ":3000 "; then
    echo "[$(date '+%H:%M:%S')] port 3000 down — killing stragglers + (re)starting next dev" >> "$LOG"
    pkill -9 -f "next-server" 2>/dev/null
    pkill -9 -f "next dev" 2>/dev/null
    sleep 1
    ./node_modules/.bin/next dev -p 3000 >> "$LOG" 2>&1 &
    sleep 9
  fi
  sleep 4
done
