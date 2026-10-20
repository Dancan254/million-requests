# million-requests

## What this is
A load-testing lab for the "Java Million Requests Roadmap". One Spring Boot app plus a pinned Docker
Compose stack, k6/wrk2 load scripts, a Grafana dashboard and a results log. Each phase of the roadmap
is added one at a time; every experiment is a prediction, a run, a fix, and a re-run.

## What it is NOT
Not a product. No domain model beyond what a lab block needs. No auth. Numbers are only valid with the
hardware block and a row in `results/RESULTS.md`.

## Package structure
com.yourjavaguy.millionrequests/
├── <block>/                 one package per lab block, added per phase (e.g. pool/, cache/, retry/)
├── shared/
│   ├── exception/           GlobalExceptionHandler (ProblemDetail)
│   └── config/              InstallOpenTelemetryAppender
└── MillionRequestsApplication

## Status
- Phase 0 (harness): done. Compose stack, dashboard, k6 + wrk2 scripts, hardware capture, results log.
- Phase 1–5: not started. No lab endpoints yet.
- No domain exceptions yet. When the first one is needed, agree on its shape before adding a hierarchy.

## Profiles
- default: dev. Tracing at 100%, INFO logs, OTLP to localhost:4318 (or the LGTM service connection).
- `load`: WARN logs, tracing sampled at 0 and export off. Used by the Compose stack.

## How to run
./mvnw spring-boot:test-run                       # dev: app + Postgres + Grafana LGTM via Testcontainers
DOCKER_CONTEXT=default docker compose up -d --build --wait   # load stack, CPU-pinned
scripts/k6.sh smoke.js                            # harness check
scripts/wrk2.sh 1000 http://localhost:8080/actuator/health 60s

## Load-run rules
- Native Docker engine only (`DOCKER_CONTEXT=default`). Docker Desktop runs in a VM, so cpuset would
  pin to VM CPUs, not to real cores.
- CPU layout (i5-1235U): CPUs 0–3 = the two P-cores with HT, 4–11 = E-cores. Default pinning:
  app 0–3, postgres 4–5, lgtm 6–7, load generator 8–11. Override with APP_CPUS, POSTGRES_CPUS,
  LGTM_CPUS, LOADGEN_CPUS. JVM flags via APP_JAVA_OPTS.
- The dashboard shows trends. Quote latency from the k6/wrk2 output, not from Grafana histograms.
- Change the dashboard in Grafana, then export it over `observability/grafana/dashboards/million-requests.json`.

## External dependencies
- PostgreSQL 18 (Compose / Testcontainers)
- Grafana LGTM 0.37.0 (Compose / Testcontainers): OTLP metrics, traces, logs
- k6 2.3.0, wrk2 @44a94c1 (built locally from load/wrk2/Dockerfile)
