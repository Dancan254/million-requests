#!/usr/bin/env bash
# Usage: scripts/wrk2.sh <rate> <url> [duration] [connections] [threads]
# wrk2 holds a fixed request rate, so latency includes time spent queued (no coordinated omission).
set -euo pipefail
cd "$(dirname "$0")/.."

rate="$1"; url="$2"; duration="${3:-180s}"; connections="${4:-100}"; threads="${5:-4}"
run_id="$(date +%Y%m%d-%H%M%S)-wrk2-${rate}rps"
mkdir -p "results/runs/$run_id"
scripts/hardware.sh > "results/runs/$run_id/hardware.txt"

DOCKER_CONTEXT=default docker run --rm \
  --network host \
  --cpuset-cpus "${LOADGEN_CPUS:-8-11}" \
  million-requests/wrk2:44a94c1 \
  -t"$threads" -c"$connections" -d"$duration" -R"$rate" --latency "$url" \
  | tee "results/runs/$run_id/wrk2.txt"

echo "run saved to results/runs/$run_id"
