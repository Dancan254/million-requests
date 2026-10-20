#!/usr/bin/env bash
# Usage: scripts/k6.sh <script.js> [extra k6 args]   e.g. scripts/k6.sh smoke.js -e RATE=500
set -euo pipefail
cd "$(dirname "$0")/.."

script="$1"; shift
run_id="$(date +%Y%m%d-%H%M%S)-$(basename "${script%.js}")"
mkdir -p "results/runs/$run_id"
scripts/hardware.sh > "results/runs/$run_id/hardware.txt"

DOCKER_CONTEXT=default docker run --rm -i \
  --network host \
  --user "$(id -u):$(id -g)" \
  --cpuset-cpus "${LOADGEN_CPUS:-8-11}" \
  -v "$PWD/load/k6:/scripts:ro" \
  -v "$PWD/results/runs/$run_id:/out" \
  -e RUN_DIR=/out \
  grafana/k6:2.3.0 run --quiet "$@" "/scripts/$script"

echo "run saved to results/runs/$run_id"
