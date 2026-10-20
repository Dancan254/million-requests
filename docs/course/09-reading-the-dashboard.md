# 09 — Reading the dashboard

## Why a dashboard when k6/wrk2 already report numbers
The load generator tells you **what** users saw. The dashboard tells you **why**: which resource ran
out first. The lesson running through Phase 1 is "the bottleneck is always a queue, and it moves", and
the dashboard is where you watch it move.

Grafana → http://localhost:3000 → **Million Requests**.

## How the numbers get there
1. **Micrometer**, inside the app, counts and times everything: HTTP requests, Hikari, Tomcat, JVM.
2. Every **5 seconds**, `spring-boot-starter-opentelemetry` pushes those numbers over OTLP to the LGTM
   container.
3. **Prometheus** inside LGTM stores them. Grafana queries Prometheus with PromQL.

Two consequences:
- The dashboard is up to 5 s behind, and every rate is averaged over a **20 s window** (`[20s]` in the
  queries). Spikes shorter than that get smoothed out.
- The latency panel is built from **histogram buckets**: counts of requests between, say, 1–2 ms and
  2–4 ms. Prometheus estimates a percentile by interpolating inside a bucket. That's why you quote the k6/wrk2
  numbers (lessons 05–07), and use the dashboard's for spotting trends.

## The panels

| Panel | Query (short form) | Healthy | Sick |
|-------|--------------------|---------|------|
| **Throughput (RPS)** | `rate(http_server_requests_milliseconds_count[20s])` | Flat, matches the load generator's rate | Below the target rate: the app can't keep up |
| **Latency p50/p99/p99.9** | `histogram_quantile(0.99, …_bucket)` | Flat lines, close together | p99 climbing while RPS stays flat: something is queueing |
| **Error rate %** | non-SUCCESS ÷ all | 0 | Anything above 0 means the RPS number includes failures |
| **CPU %** | `process_cpu_usage`, `system_cpu_usage` | App below ~80% | App near 100%: CPU is the queue. Whole host near 100%: the load generator or something else is competing |
| **Heap used** | `jvm_memory_used_bytes{area="heap"}` | Sawtooth: fills, GC empties it | The floor creeping up run over run, or pinned near max |
| **GC pauses** | `jvm_gc_pause_max_milliseconds`, pause ms/s | Small, rare | Pauses lining up with p99.9 spikes |
| **Tomcat threads** | busy / current / max (200) | Busy well below max | Busy = 200: Tomcat's thread pool is the queue |
| **Hikari connections** | active / **pending** / idle / max (10) | Pending = 0 | Pending > 0: requests are waiting for a DB connection. The pool is the queue |

## Two things to know about the data
1. **The Compose health check is filtered out.** Compose polls `/actuator/health/readiness` every 5 s.
   Every request panel excludes `uri="/actuator/health/**"`, so an idle stack shows 0 RPS, not 0.2.
2. **"Whole host" CPU means the whole laptop.** Measured: busying 4 of the 12 cores raised
   `system_cpu_usage` by about 33%, whichever cores they were on. During a run it includes k6/wrk2.
   Idle, it already showed ~8% from other apps. Close them before measuring.

## How to read it during a run
1. Is RPS at the target? If not, something is saturated.
2. Find the resource that's full: CPU near 100%, Tomcat busy at max, Hikari pending above 0.
3. Check that the latency climb started when that resource filled up. That's your bottleneck.
4. Apply the fix, re-run, and see which resource fills up next.

## Changing the dashboard
The JSON in `observability/grafana/dashboards/million-requests.json` is the source. To change it:
1. Edit the dashboard in Grafana.
2. Grafana refuses to save a provisioned dashboard, so click **Copy JSON** in its "Cannot save"
   message.
3. Paste that over the file and commit it.

## Exercise
During a run: RPS is flat below your target, p99 is climbing, CPU is 35%, Tomcat busy is 12, and
Hikari pending is 40. Where is the bottleneck?

<details><summary>Answer</summary>

The **Hikari pool**. 40 requests are waiting for a database connection while CPU and Tomcat threads
have room to spare. Next step: check how long each connection is held (the query time), then apply
Little's Law to the pool size.
</details>
