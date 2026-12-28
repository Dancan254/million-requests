[![Million Requests. How far does one Java box go? Measured, not claimed.](docs/images/banner.png)](docs/course/README.md)

<div align="center">

**A lab that finds out how far one Java box goes.**<br>
Spring Boot 4, a load-testing setup you can repeat, and a 12-lesson course on reading the numbers.

### [Start the course →](docs/course/README.md)

[How it works](#how-it-works) · [Run it](#run-it) · [Where it stands](#where-it-stands) · [Results](results/RESULTS.md)

</div>

## How it works

![Four steps: predict the result in writing, run at a fixed rate three times, fix one bottleneck, then re-run and compare the numbers.](docs/images/how-it-works.png)

Each episode changes one thing. The lesson running through all of them: the bottleneck is always a queue, and it moves.

**Always say which million.** These are five different claims:

- 1M requests in **total**
- 1M virtual threads **at the same time**
- 1M events per second **inside one process**
- 1M **open connections**
- 1M HTTP requests **per second**

## The setup

![k6 or wrk2 sends HTTP requests to a Spring Boot app, which uses PostgreSQL and sends metrics to Grafana. Each part is pinned to its own CPU cores, and results go to RESULTS.md.](docs/images/architecture.png)

**Built with** Java 25 · Spring Boot 4.1 · PostgreSQL 18 · Flyway · OpenTelemetry · Grafana LGTM · k6 · wrk2 · Testcontainers

## Run it

You need Java 25 and Docker.

```bash
./mvnw spring-boot:test-run      # the app, Postgres and Grafana, all started for you
./mvnw test                      # integration tests against a real Postgres
```

For load runs, use the pinned Compose stack on the native Docker engine:

```bash
export DOCKER_CONTEXT=default
docker compose up -d --build --wait
scripts/k6.sh smoke.js                                          # check the setup works
scripts/wrk2.sh 1000 http://localhost:8080/actuator/health 60s  # fixed-rate tail latency
```

Then open Grafana at http://localhost:3000 and pick the **Million Requests** dashboard.

## How the numbers stay honest

- `scripts/hardware.sh` runs before every load run and saves CPU, RAM, OS, JDK, power state and CPU
  pinning next to the results.
- Each container is pinned to its own cores, so runs are comparable and the load generator doesn't
  steal CPU from the app.
- The `load` profile turns logging down to WARN and tracing off. Both are measured on purpose later.
- wrk2 holds a fixed rate, so its latency includes queueing time (no coordinated omission).
- Quote latency from the k6/wrk2 output. The Grafana histograms show trends only.

## Where it stands

| Part | Question | Status |
|---|---|---|
| 0. The setup | How do you measure without lying to yourself? | **Done** |
| 1. Bottleneck lab, 7 blocks | Why do systems fall over? | Next. No lab endpoints yet |
| 2. A million on a laptop | How far does one Java box go? | Not started |
| 3. AWS | What does 1M requests a second actually take? | Not started |

## Decisions

[ADR-0001](docs/adr/0001-single-app-harness.md): one Spring MVC app for the lab, split later. Smaller choices are in [DECISIONS.md](DECISIONS.md).

## Who made this

**Ian Dancan** ([@your_javaguy](https://www.youtube.com/@your_javaguy)), a backend engineer in Nairobi who teaches Java and Spring Boot.
