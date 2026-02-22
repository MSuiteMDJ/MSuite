#!/usr/bin/env bash
set -euo pipefail

PORT="${1:-}"
MODE="${2:---kill}"

if [[ -z "$PORT" ]]; then
  echo "Usage: bash scripts/ensure-port-free.sh <port> [--kill|--fail]" >&2
  exit 1
fi

if ! command -v lsof >/dev/null 2>&1; then
  echo "lsof is required to check port usage" >&2
  exit 1
fi

pid="$(lsof -tiTCP:"$PORT" -sTCP:LISTEN 2>/dev/null || true)"

if [[ -z "$pid" ]]; then
  exit 0
fi

if [[ "$MODE" == "--fail" ]]; then
  echo "Port $PORT is in use by PID $pid" >&2
  exit 1
fi

echo "Port $PORT is in use by PID $pid. Stopping it..."
kill -TERM $pid 2>/dev/null || true
sleep 1

pid_after="$(lsof -tiTCP:"$PORT" -sTCP:LISTEN 2>/dev/null || true)"
if [[ -n "$pid_after" ]]; then
  kill -KILL $pid_after 2>/dev/null || true
  sleep 1
fi

pid_final="$(lsof -tiTCP:"$PORT" -sTCP:LISTEN 2>/dev/null || true)"
if [[ -n "$pid_final" ]]; then
  echo "Port $PORT is still in use by PID $pid_final" >&2
  exit 1
fi
