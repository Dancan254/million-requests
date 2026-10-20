# 12 — Running an experiment

## Why a fixed protocol
Without a written prediction, any result looks reasonable after the fact. Without warm-up and
repeats, you measure the JIT compiler and noise. This protocol is the roadmap's ground rules turned
into steps. Follow it for every run you plan to quote.

## The protocol

### 1. Write the prediction
In `results/RESULTS.md`, before running: the expected RPS and p99, and **why**. Use Little's Law,
pool sizes, or a CPU budget (lessons 02 and 04). "About 20 RPS, because pool = 1 and query = 50 ms" can be
checked. "Should be fast" can't.

### 2. Prepare the machine
- Plugged in. Power profile `performance`, not `balanced` or power-saver:
  `powerprofilesctl set performance`
- Close the browser, IDE indexing, and anything else using CPU. The dashboard's whole-host CPU line
  should be near idle.
- Start the stack:
  ```bash
  export DOCKER_CONTEXT=default
  docker compose up -d --build --wait
  ```

### 3. Warm up (30–60 s, not recorded)
The JVM starts by interpreting bytecode and compiles the hot code paths to machine code as they run.
The first seconds are slow for reasons that have nothing to do with your experiment.

**Seen in this lab:** the first k6 run with no warm-up, at 2,000 RPS, had p99 = 19.5 ms. The next run
at 1,000 RPS, on a warmed JVM, had p99 = 2.07 ms. The rate also changed between those runs, so this
doesn't isolate the effect, but the gap is the kind warm-up produces.

```bash
scripts/k6.sh smoke.js -e RATE=1000 -e DURATION=60s     # warm-up, throw this one away
```

### 4. Measure: 2–3 minutes, 3 times
```bash
scripts/wrk2.sh 1000 http://localhost:8080/<endpoint> 180s 100 4
```
Run it 3 times and report the **median** run, not the best one. Each run saves its output and
`hardware.txt` to `results/runs/<id>/`.

### 5. Check the run is valid
- k6: `dropped_iterations` = 0. wrk2: `Requests/sec` ≈ the `-R` you asked for. Otherwise the target
  rate never happened.
- Error rate: if it's above 0, report it next to the RPS. Never quote RPS without it.
- Whole-host CPU: if the load generator's cores were saturated, the bottleneck may be the generator,
  not the app.

### 6. Log the row
| Date | Phase / block | Stack + config | Prediction | RPS | p50 / p99 / p99.9 (ms) | Errors % | CPU % | Notes |
|------|---------------|----------------|------------|-----|------------------------|----------|-------|-------|
| 2026-10-18 | 1 / 2 | MVC platform threads, Hikari=1, `load` profile | 20 RPS (1 ÷ 0.05 s) | … | … | … | … | run id |

### 7. Explain the gap
Prediction vs measured. Did you get it right, and for the right reason? A miss is useful: it shows
which part of your mental model was wrong.

### 8. Fix and re-run
Every failure demo ends with the fix and a new row: same protocol, one variable changed. The
second row is the end of the story.

## Checklist before quoting a number anywhere
- [ ] Hardware, JDK and where the load generator ran are stated
- [ ] It says which million it is
- [ ] p99 and error rate are shown next to RPS
- [ ] A row exists in `results/RESULTS.md`
- [ ] The exact script and config are in the repo

## Exercise
Write the prediction row for this experiment, before running anything: the Tomcat pool is 200
threads, each request blocks its thread for 100 ms, and wrk2 sends 3,000 RPS.

<details><summary>Answer</summary>

Max throughput = 200 ÷ 0.1 s = **2,000 RPS** (Little's Law). wrk2 will report about 2,000
`Requests/sec`, below the 3,000 asked for. The extra 1,000 per second wait in line, so p99 grows for
as long as the run lasts. On the dashboard, Tomcat busy threads sit at 200.
</details>
