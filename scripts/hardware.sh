#!/usr/bin/env bash
# Prints the hardware block every run must state (roadmap ground rule 4).
set -euo pipefail

power_source() {
  for supply in /sys/class/power_supply/{AC,ADP}*/online; do
    [[ -r "$supply" ]] || continue
    [[ "$(cat "$supply")" == "1" ]] && echo "plugged in" || echo "ON BATTERY"
    return
  done
  echo "unknown"
}

power_profile() {
  if command -v powerprofilesctl >/dev/null; then powerprofilesctl get; return; fi
  cat /sys/firmware/acpi/platform_profile 2>/dev/null || echo "unknown"
}

echo "date:          $(date -Iseconds)"
echo "cpu:           $(lscpu | sed -n 's/^Model name:[[:space:]]*//p')"
echo "cpus:          $(nproc) logical"
echo "ram:           $(free -h | awk '/^Mem:/ {print $2}')"
echo "os:            $(. /etc/os-release && echo "$PRETTY_NAME") / kernel $(uname -r)"
echo "docker:        $(DOCKER_CONTEXT=default docker version --format '{{.Server.Version}}') (native engine)"
echo "app jdk:       $(DOCKER_CONTEXT=default docker run --rm eclipse-temurin:25-jre-alpine java -version 2>&1 | head -1)"
echo "power:         $(power_source), profile $(power_profile)"
echo "cpu pinning:   app=${APP_CPUS:-0-3} postgres=${POSTGRES_CPUS:-4-5} lgtm=${LGTM_CPUS:-6-7} loadgen=${LOADGEN_CPUS:-8-11}"
echo "app heap/gc:   ${APP_JAVA_OPTS:--XX:+UseG1GC -Xms1g -Xmx1g}"
