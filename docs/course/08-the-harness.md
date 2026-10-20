# 08 — The harness

## Why a harness
Every experiment in this lab changes one thing (pool size, thread model, GC, cache) and keeps
everything else fixed. If the setup drifts between runs (a browser on the same cores, a different
heap, a laptop on battery), you end up measuring the drift. The harness keeps everything else the same
so the one change is what shows up in the numbers.

## The pieces

```
 k6 / wrk2  ──HTTP──▶  Spring Boot app  ──JDBC──▶  PostgreSQL
 CPUs 8-11             CPUs 0-3          │          CPUs 4-5
                                         └─OTLP every 5s─▶  Grafana LGTM
                                                            CPUs 6-7
```

| Piece | File | Job |
|-------|------|-----|
| App | `src/`, `Dockerfile` | The system under test |
| PostgreSQL 18 | `compose.yaml` | The database lab blocks will put pressure on |
| Grafana LGTM | `compose.yaml` | Prometheus, Grafana, Tempo and Loki in one container. Receives the app's metrics |
| k6 | `load/k6/`, `scripts/k6.sh` | Scripted scenarios (lessons 05–07) |
| wrk2 | `load/wrk2/`, `scripts/wrk2.sh` | Fixed-rate runs for honest tail latency (lessons 05–07) |
| Hardware capture | `scripts/hardware.sh` | Saves the machine's details next to every run |
| Results log | `results/RESULTS.md` | One row per run. No row, no claim |

## CPU pinning: the most important hygiene rule
The i5-1235U has two kinds of cores:

| CPUs | Type | Max clock |
|------|------|-----------|
| 0–3 | 2 performance cores, each with 2 hyper-threads | 4.4 GHz |
| 4–11 | 8 efficiency cores | 3.3 GHz |

Without pinning, the OS moves the app between fast and slow cores from run to run, and the load
generator competes with the app for the same CPU. Both change the numbers for reasons that have
nothing to do with the experiment. So `compose.yaml` gives each container its own cores (`cpuset`):

- App on 0–3, so it always gets the P-cores
- Load generator on 8–11, so it can't steal the app's CPU
- Postgres on 4–5, LGTM on 6–7

Override with `APP_CPUS=0-1` and similar variables. The Phase 3 "container CPU limits" angle is just
that override.

**Why the native Docker engine?** Docker Desktop runs containers inside a virtual machine. There,
`cpuset: 0-3` pins to the VM's CPUs 0–3, which can sit on any real core. The scripts set
`DOCKER_CONTEXT=default` to use the native engine, so the pins map to real cores.

## The `load` profile
The Compose stack runs the app with `SPRING_PROFILES_ACTIVE=load` (`application-load.yml`):

| Setting | Dev | `load` | Why |
|---------|-----|--------|-----|
| Log level | INFO | WARN | Writing a log line per request costs throughput. Phase 3 measures exactly that, so it's off by default |
| Tracing | 100% sampled | 0%, export off | Same reason: tracing overhead is its own experiment |
| Metrics | On | On | We need these to see what's happening |

Rule: if a run changes one of these, say so in the results row.

## Memory and JVM flags
- `APP_MEMORY` (default `2g`) is the container's memory limit.
- `APP_JAVA_OPTS` (default `-XX:+UseG1GC -Xms1g -Xmx1g`) sets the heap and GC. It's passed as
  `JDK_JAVA_OPTIONS`, which the `java` launcher reads by itself.

Heap min = max (`-Xms` = `-Xmx`) so the heap doesn't resize mid-run. A heap resize is another change
that isn't the experiment.

## Two ways to run the app
| Command | Use it for |
|---------|-----------|
| `./mvnw spring-boot:test-run` | Dev. Testcontainers starts Postgres and LGTM for you. Not pinned, so never measure with it |
| `docker compose up -d --build --wait` | Load runs. Pinned, `load` profile, the same every time |

## Exercise
1. You run a test with Docker Desktop instead of the native engine and get different numbers. Why?
2. You want to know what logging every request costs. What's the one thing you change?

<details><summary>Answers</summary>

1. Docker Desktop runs containers in a VM, so `cpuset` pins to the VM's CPUs, not to real P-cores or
   E-cores. The app may share cores with k6, or land on slow cores.
2. The log level in the `load` profile (WARN → INFO), and nothing else. Then compare against a run
   with WARN, same rate, same pins.
</details>
