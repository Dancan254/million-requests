# 03 — Latency is a distribution

## Why
"The endpoint takes 2 ms" sounds like one fact. It isn't. Send the same request ten times and you get
ten different numbers. To describe latency honestly you need to describe the whole spread, not one
value.

## See it yourself
Ask curl how long each request took, ten times in a row:

```bash
for i in $(seq 1 10); do
  curl -s -o /dev/null -w "%{http_code} %{time_total}\n" localhost:8080/actuator/health
done
```

What this laptop printed (time in seconds):
```
200 0.001604
200 0.001890
200 0.001714
200 0.001418
200 0.001712
200 0.001548
200 0.001636
200 0.002557     ← one request was ~2.5× slower than the fastest
200 0.001462
200 0.001046
```

Same request, same server, nothing else running: 1.0 ms to 2.6 ms. The variation comes from the OS
scheduling threads, CPU caches, garbage collection, the network stack, and more. You can't remove it,
so you measure it.

## Sorting is the trick
Sort those ten numbers, fastest first:

```
1.05  1.42  1.46  1.55  1.60 | 1.64  1.71  1.71  1.89  2.56   (ms)
```

Now ask "how slow is the request at position X?":
- **p50 (the median)**: half are faster. Here ≈ 1.6 ms. The typical request.
- **p90**: 90% are faster. Here ≈ 1.9 ms.
- **max**: the slowest one. 2.56 ms.

With thousands of requests you also look at:
- **p99**: 1 in 100 requests is slower than this.
- **p99.9**: 1 in 1,000 is slower than this.

These high percentiles are called the **tail**.

## Why not the average?
Imagine 100 requests: 99 take 1 ms, and 1 takes 1,000 ms (a one-second stall).

| Statistic | Value | Honest? |
|-----------|-------|---------|
| Average | (99 × 1 + 1,000) ÷ 100 = **10.99 ms** | No: not a single request took 11 ms |
| p50 | **1 ms** | Yes: the typical request |
| p99 | **1 ms** | Just barely misses it (at most 1 request in 100 is slower) |
| max | **1,000 ms** | Yes: the stall is visible |

The average mixes the fast majority and the slow outlier into a number that describes neither. That's
why this lab never reports averages.

## Why the tail matters more than it seems
"Only 1 in 100 requests is slow" sounds fine. But a real page load triggers many requests (HTML, API
calls, images). If one page makes 40 requests:

```
chance that ALL 40 are fast = 0.99⁴⁰ ≈ 0.67
```

So about **1 in 3 page loads** hits at least one slow request. The p99 is something users see
often, not a rare edge case.

## Exercise
Ten latencies, in ms: `3, 1, 2, 2, 50, 2, 1, 3, 2, 2`.
1. What's the average?
2. What's the median (p50)?
3. Which of the two describes a typical request better?

<details><summary>Answers</summary>

1. Sum = 68, so the average is **6.8 ms**.
2. Sorted: 1, 1, 2, 2, 2, 2, 2, 3, 3, 50. The median is **2 ms**.
3. The median. Nine of ten requests took 3 ms or less, and the average is pulled up by the single 50 ms
   one.
</details>
