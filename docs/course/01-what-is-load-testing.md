# 01 — What is load testing?

## The problem
You build an endpoint. You call it from your browser, it answers in 2 ms, all tests pass. You ship it.

On launch day 3,000 people use it at once. Responses take 8 seconds, then start failing with errors.
Nothing in your code changed. What changed is the **load**: how much work arrives at the same time.

Unit tests and integration tests check that code is **correct**, one request at a time. They can't
tell you what happens when thousands of requests compete for the same CPU, threads, memory and
database connections. That's what load testing is for.

> **Load testing** = sending a controlled amount of traffic at a system, on purpose, and measuring how
> it behaves.

"Controlled" is the key word. You decide how much traffic, for how long, and you measure what happens,
so you can repeat the test and compare the results.

## An analogy: the coffee shop
A coffee shop has 2 baristas. Each drink takes 1 minute to make.

- 1 customer arrives → served in 1 minute. Great.
- 2 customers arrive together → both served in 1 minute. Still great.
- 10 customers arrive together → the last one waits **5 minutes**. The baristas aren't slower. The
  customers are waiting in **line**.

That's a load problem. Making each drink faster helps a little. The real limit is the number of
baristas. Software works the same way. Swap baristas for threads or database connections, and
customers for requests. Lesson 04 builds on this.

## What can go wrong under load
| Symptom | What it looks like | Typical cause |
|---------|--------------------|---------------|
| Slow responses | Requests that took 2 ms now take 2 s | Requests waiting in a queue for threads, connections or CPU |
| Errors | Timeouts, 500s, "connection refused" | A queue filled up, or a wait went past a timeout |
| Crashes | Out of memory, the process dies | Too much work held in memory at once |
| Cascades | Service A slows, so B's retries make A slower still | Retries and timeouts tuned without load in mind |

None of these show up with one user.

## Kinds of load test
They're all the same activity with a different traffic shape and a different question:

| Kind | Traffic shape | Question it answers | Where it shows up in this lab |
|------|---------------|---------------------|-------------------------------|
| **Smoke** | Tiny: 1 user, a few requests | Does the test itself work? | Lesson 05, `smoke.js` |
| **Load** | Expected traffic, held steady | Is it OK on a normal day? | Every Phase 1 "predict and measure" run |
| **Stress** | Above normal, increasing | What breaks first, and how? | Phase 1 block 7 (ceiling run) |
| **Spike** | Sudden jump | Does it survive a burst? | Phase 1 block 3 (cache stampede) |
| **Soak** | Normal, for hours | Does it degrade over time (memory leaks)? | Not in this roadmap |
| **Breakpoint** | Keep increasing until it fails | What's the maximum? | Phase 1 block 1 (cost floor), Phase 2 |

## What a load test is made of
Every load test, in any tool, has the same three parts:

1. **A load generator**: a program that sends requests (in this lab: k6 and wrk2).
2. **The system under test**: what receives them (our Spring Boot app, plus Postgres).
3. **Measurements**: how fast, how many, how many failed (from the load generator and the dashboard).

The rest of this course is about doing each part honestly.

## Exercise
1. A bakery has 3 ovens, and each batch of bread takes 20 minutes. What is the most batches it can
   bake per hour, no matter how many orders come in?
2. Your endpoint answers in 5 ms in your browser. Does that tell you how it behaves with 500 users at
   once? Why or why not?

<details><summary>Answers</summary>

1. Each oven does 60 ÷ 20 = 3 batches an hour, so 3 ovens = **9 batches/hour**. More orders only make
   the line longer. The ovens are the limit.
2. No. With one user nothing competes for threads, connections or CPU. Under load, most of the time
   is spent **waiting** for those, and a single request never waits.
</details>
