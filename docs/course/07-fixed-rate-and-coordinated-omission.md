# 07 — Fixed rate, and the lie most tools tell

## Why
Real users don't wait for each other. When your server slows down, people keep arriving at the same
rate, and the line grows. A load test that slows down along with the server hides exactly the
moments you need to see. This lesson is about sending traffic at a **fixed rate**, and about the
measuring mistake called **coordinated omission**.

## Closed vs open
| | Closed model (lesson 06) | Open model (this lesson) |
|-|--------------------------|--------------------------|
| You choose | Number of users | Requests per second |
| New request sent when | The user's previous one returns | The clock says so, no matter what |
| Server slows down → | Fewer requests are sent | Same number sent, line grows |
| Like | A fixed group of employees using an internal tool | The public arriving at a website |

To ask "what happens at N requests per second?" you need the open model.

## The script
`load/k6/course/03-fixed-arrival-rate.js`:

```javascript
export const options = {
  scenarios: {
    steady: {
      executor: 'constant-arrival-rate',
      rate: 100,           // start 100 requests...
      timeUnit: '1s',      // ...every second
      duration: '30s',
      preAllocatedVUs: 10, // VUs ready at the start
      maxVUs: 50,          // k6 may add more if requests pile up
    },
  },
};
```

Here VUs are just workers. k6 starts a new request every 10 ms whether earlier ones have finished or
not, and grabs a free VU to send it.

## Run it
```bash
scripts/k6.sh course/03-fixed-arrival-rate.js
```

What this laptop printed:
```
checks_succeeded...: 100.00% 3001 out of 3001
http_req_duration..: avg=1.88ms min=573.37µs med=1.96ms max=4.51ms p(90)=2.24ms p(95)=2.33ms
http_req_failed....: 0.00%  0 out of 3001
http_reqs..........: 3001   100.028987/s
vus_max............: 10
```

- Asked for 100 RPS, got **100.03 RPS**. The rate held.
- Only 10 VUs were ever needed. Little's Law again: 100 RPS × ~0.002 s ≈ **0.2** requests in flight
  on average, so 10 workers is plenty.

**The line to check in every fixed-rate run:** if k6 runs out of VUs, it skips requests and reports
`dropped_iterations`. If that number appears, the rate you asked for **didn't happen**, and the
results describe a different test. The lab's `smoke.js` prints it every time.

## Coordinated omission
Picture a closed-model tool with 10 connections aiming at 1,000 RPS. The server freezes for 1 second
(a long GC pause):

1. 10 requests are stuck, and each records ~1 s. Fine so far.
2. During that second the tool sends **nothing**: all 10 connections are waiting.
3. But 1,000 real users would have arrived in that second, and they would **all** have waited.

The tool records **10** slow requests instead of **~1,000**. The p99 looks great, and the users had a
terrible second. The tool slowed down at the same moment as the server (it *coordinated*), so the bad
requests were *omitted*. That's **coordinated omission**, and many popular tools have it.

k6's arrival-rate mode avoids most of it, because it keeps sending on schedule. But k6 measures
latency from when a request was **actually sent**, so if it has to drop or delay requests, that
waiting isn't counted.

## wrk2: built against this exact problem
wrk2 plans the send time of every request in advance (`-R 1000` = one every millisecond) and measures
latency from the **planned** time. If a request was due at t = 100 ms but went out at t = 900 ms
because the connection was busy, it counts 800 ms of waiting, which is what a user would have
experienced.

```bash
scripts/wrk2.sh <rate> <url> [duration] [connections] [threads]
scripts/wrk2.sh 1000 http://localhost:8080/actuator/health 30s 50 2
```

What this laptop printed:
```
 50.000%    1.82ms      ← p50
 99.000%    3.18ms      ← p99
 99.900%   13.08ms      ← p99.9
  29963 requests in 30.00s
Requests/sec:    998.70 ← did it hold the rate? If this is below -R, the server couldn't keep up
```

| Flag | Meaning | Rule of thumb |
|------|---------|---------------|
| rate (`-R`) | Requests per second to hold | Start at your prediction |
| connections (`-c`) | Open connections | Enough that none has to carry more than it can |
| threads (`-t`) | wrk2's own threads | At most the cores the load generator has (4) |

wrk2 prints `Non-2xx` or `Socket errors` lines only when something failed. Look for them.

## Which tool when
| Question | Tool |
|----------|------|
| "Does this flow work under realistic traffic?" (logins, random IDs, checks on bodies) | k6 |
| "What's the honest p99 at exactly N RPS?" | wrk2 |
| "What's the maximum?" | wrk2, stepping the rate up until `Requests/sec` falls short |

Don't compare numbers **across** tools. They measure from different start points. Compare runs of
the same tool with the same settings, with one thing changed.

## Why wrk2 is built from source here
wrk2 has no releases or official image, so `load/wrk2/Dockerfile` builds a pinned commit. Its bundled
LuaJIT produces an object file modern linkers misread, which made wrk2 crash on startup with
`PANIC: unprotected error in call to Lua API`. The Dockerfile patches one Makefile line so LuaJIT emits
C source instead.

## Exercise
1. A closed-model test reports p99 = 5 ms. The server had three 2-second GC pauses during the run.
   Do you trust the p99?
2. You run wrk2 with `-R 5000` and it reports `Requests/sec: 3100`. What happened?

<details><summary>Answers</summary>

1. No. During each pause the tool stopped sending, so very few slow requests were recorded. Re-run
   with a fixed-rate tool (wrk2) and the pauses will show up in the tail.
2. The system couldn't keep up with 5,000 RPS. ~3,100 is near the ceiling for this setup. Next, check
   whether the **app** is saturated or the **load generator** is (lesson 09).
</details>
