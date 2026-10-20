# 04 — Why systems slow down

## Why
When a system gets slow under load, the code usually didn't get slower. Each request still needs the
same CPU time. What grows is the time requests spend **waiting their turn**. Once you see a server as
a set of queues, load-test results start to make sense.

## Every resource is a queue
A request passes through a chain of limited resources. Each one serves a fixed number at a time; the
rest wait in line:

```
 request ──▶ [ Tomcat threads: 200 ] ──▶ [ Hikari DB connections: 10 ] ──▶ [ Postgres CPU ] ──▶ response
              line forms here if          line forms here if                 line forms here if
              all 200 are busy            all 10 are busy                    all cores are busy
```

Our app has exactly these. The dashboard (lesson 09) shows each one filling up: Tomcat "busy" threads,
Hikari "pending" connections, CPU %.

## Waiting explodes near 100% busy
How busy a resource is, from 0% to 100%, is its **utilization**. The surprise is that waiting doesn't
grow evenly with utilization. It stays small, then shoots up near the end.

A standard queueing formula (for one server with randomly arriving requests) gives:

```
time in system = service time ÷ (1 − utilization)
```

For a service time of **10 ms**:

| Utilization | Time a request spends in the system | |
|-------------|--------------------------------------|---|
| 50% | 10 ÷ 0.5 = **20 ms** | |
| 80% | 10 ÷ 0.2 = **50 ms** | |
| 90% | 10 ÷ 0.1 = **100 ms** | |
| 95% | 10 ÷ 0.05 = **200 ms** | |
| 99% | 10 ÷ 0.01 = **1,000 ms** | a whole second, for 10 ms of real work |

Plotted, it looks like a hockey stick:

```
latency
  │                                   ╱
  │                                  ╱
  │                                 ╱
  │                              _-╯
  │                       __--‾‾
  │______________-----‾‾‾‾
  └──────────────────────────────────── utilization
  0%                    80%   90%  100%
```

Three things follow from this:
1. **Running "at 100%" isn't efficient, it's broken.** Healthy systems keep their bottleneck well
   below full.
2. **Going from 90% to 95% busy doubles latency.** A small rise in traffic near the limit causes a
   big rise in latency.
3. **The p99 goes up first.** Requests that happen to arrive in a burst wait the longest, so the
   tail grows before the median does.

## The bottleneck is the fullest queue, and it moves
Whichever resource hits its limit first is the **bottleneck**. It sets the throughput for the whole
system (Little's Law, lesson 02).

Fix it (more connections, a cache, a faster query) and throughput rises **until the next resource
fills up**. Then that one is the bottleneck. Say:
1. Hikari pool too small → enlarge it
2. → now Postgres CPU is full → add a cache
3. → now Tomcat threads are all busy → switch to virtual threads
4. → now the database pool is the limit again …

That is Phase 1 of the roadmap: seven experiments that each find a queue, fill it, and fix it.

## Exercise
1. A resource is 50% busy and requests take 20 ms in it. Using the formula, roughly how long will
   they take at 90% busy?
2. You double the Hikari pool and throughput barely changes. What does that tell you?

<details><summary>Answers</summary>

1. Service time = 20 × (1 − 0.5) = 10 ms. At 90%: 10 ÷ 0.1 = **100 ms**, five times slower.
2. The pool **wasn't the bottleneck** (or isn't any more). Something else is full: find the
   resource at its limit, using CPU, Tomcat threads, or Postgres.
</details>
