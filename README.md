# million-requests

How far does one Java box go, and what does it take to hit a million? A lab that answers with measured
numbers instead of claims.

## What this is
A Spring Boot 4 app and a reproducible load-testing harness. Each episode changes one variable, writes
a prediction first, measures RPS with p50/p99/p99.9 and error rate, then fixes the bottleneck and
re-runs. The lesson running through all of it: the bottleneck is always a queue, and it moves.

**Always say which million.** 1M requests *total*, 1M *concurrent* virtual threads, 1M events per
second *in-process*, 1M concurrent *connections*, and 1M HTTP requests *per second* are five different
claims.

## Teaching sequence

| Part | Phases | Question |
|------|--------|----------|
| 0 | Harness | How do you measure without lying to yourself? |
| 1 | Bottleneck lab (7 blocks) | Why do systems fall over? |
| 2 | Laptop million demos + angles | How far does one Java box go? |
| 3 | AWS | What does 1M RPS actually take? |

## Architecture

```mermaid
%%{init: {'theme':'base', 'themeVariables': {
  'primaryColor':'#1a1a2e','primaryBorderColor':'#f0196a','primaryTextColor':'#ffffff',
  'lineColor':'#f0196a','secondaryColor':'#12121f','fontFamily':'monospace'
}}}%%
flowchart LR
  LoadGen[k6 / wrk2<br/>CPUs 8-11] -->|HTTP| App[Spring Boot app<br/>CPUs 0-3]
  App -->|JDBC via Hikari| DB[(PostgreSQL<br/>CPUs 4-5)]
  App -->|OTLP metrics every 5s| LGTM[Grafana LGTM<br/>CPUs 6-7]
  LoadGen -->|summary| Results[results/RESULTS.md]
```

```mermaid
%%{init: {'theme':'base', 'themeVariables': {
  'primaryColor':'#1a1a2e','primaryBorderColor':'#f0196a','primaryTextColor':'#ffffff',
  'lineColor':'#f0196a','secondaryColor':'#12121f','fontFamily':'monospace'
}}}%%
sequenceDiagram
  participant You
  participant Log as RESULTS.md
  participant Gen as k6 / wrk2
  participant App as App
  participant G as Grafana
  You->>Log: write the prediction (Little's Law, pool sizes, CPU budget)
  You->>Gen: run (warm-up 30-60s, measure 2-3 min, 3 times)
  Gen->>App: fixed-rate requests
  App-->>G: RPS, p99, errors, CPU, heap, GC, Tomcat, Hikari
  Gen-->>You: RPS, p50 / p99 / p99.9, error rate
  You->>Log: median run + hardware block
```

## Tech stack
Java 25 · Spring Boot 4.1 · PostgreSQL 18 · Flyway · OpenTelemetry (OTLP) · Grafana LGTM · k6 · wrk2 · Testcontainers · Docker Compose

## Getting started
```bash
./mvnw spring-boot:test-run      # dev: app + Postgres + Grafana, all via Testcontainers
./mvnw test                      # integration tests against a real Postgres
```

Load runs use the pinned Compose stack on the native Docker engine:
```bash
export DOCKER_CONTEXT=default
docker compose up -d --build --wait
scripts/k6.sh smoke.js                                          # harness check
scripts/wrk2.sh 1000 http://localhost:8080/actuator/health 60s  # fixed-rate tail latency
```
Grafana: http://localhost:3000 → dashboard **Million Requests**.

## Measurement hygiene
- `scripts/hardware.sh` runs before every load run and saves CPU, RAM, OS, JDK, power state and CPU
  pinning next to the results.
- Each container is pinned to its own cores, so runs are comparable and the load generator doesn't
  steal CPU from the app.
- The `load` profile turns logging down to WARN and tracing off. Both are measured on purpose later.
- wrk2 holds a fixed rate, so its latency includes queueing time (no coordinated omission).
- Quote latency from the k6/wrk2 output. The Grafana histograms show trends only.

## Lessons
How everything is measured and what the numbers mean: [docs/course](docs/course/README.md), a small course from "what is load testing?" to running experiments.

## Architecture decisions
- [ADR-0001](docs/adr/0001-single-app-harness.md) — One Spring MVC app as the lab harness, split later

## Status
- Phase 0 (harness): done.
- Phase 1 (bottleneck lab): next. No lab endpoints exist yet.
- Phases 2–5: not started.
