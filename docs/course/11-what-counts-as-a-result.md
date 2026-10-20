# 11 — What counts as a result

## Why
You now know how to generate load and read the output. The last step before running real
experiments is agreeing what a **result** is: what must be reported every time, so that a number
means something to someone else, or to you in three months.

## A result has four parts

| Part | Example (from this lab) | Without it |
|------|-------------------------|------------|
| Throughput | 1,000 RPS | You don't know how much work was done |
| Latency percentiles | p50 0.73 ms, p99 2.07 ms, p99.9 6.12 ms | You don't know what users felt |
| Error rate | 0% | Fast failures look like success (lesson 02) |
| Hardware and setup | i5-1235U, app on 4 P-core threads, k6 on separate E-cores, JDK 25 | Nobody can compare or reproduce it |

`scripts/k6.sh` and `scripts/wrk2.sh` save the hardware part automatically to `hardware.txt` next to
every run.

## Warm-up changes the result
Java starts by interpreting bytecode, and compiles the hot code paths to fast machine code while it
runs (the JIT compiler). The first seconds of any run are slower for reasons that have nothing to do
with your experiment.

Seen in this lab: the first k6 run, with no warm-up, at 2,000 RPS had p50 0.57 ms but **p99 19.5 ms
and p99.9 44.9 ms**. A later run at 1,000 RPS on a warmed-up JVM had p99 2.07 ms. The rate changed too,
so this doesn't isolate warm-up, but the gap is the kind it produces. Rule: **warm up 30–60 s, throw
those results away, then measure.**

## Say which million
This roadmap is about "a million", and there are five different millions:

| Claim | Means | Where |
|-------|-------|-------|
| 1M requests **total** | Volume over a run of a few minutes | Laptop, easy |
| 1M **concurrent** virtual threads | 1M tasks alive at once: a memory question | Laptop |
| 1M events **per second, in-process** | No network at all (a JMH benchmark) | Laptop |
| 1M concurrent **connections** | Mostly idle sockets held open | AWS (laptop with tricks) |
| 1M HTTP requests **per second** | The hard one | AWS, several machines |

Never say "per second" when you mean "total". Say which million in the title or first sentence of
anything you publish.

## The prediction is part of the result
Every run starts with a written prediction and its reasoning, using Little's Law (lesson 02) or the
queue picture (lesson 04):

> "Hikari pool = 1, query = 50 ms → max 1 ÷ 0.05 = **20 RPS**. With 100 users, 80 wait in line and
> latency climbs."

A prediction in that form can be **wrong**, and finding out why is how you learn. "It should be fast"
can't be wrong, so it teaches nothing.
