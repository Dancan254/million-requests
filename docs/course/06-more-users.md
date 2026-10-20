# 06 — More users

## Why
One user never waits for anyone. To see load you need many clients at once. But "10 users" can
mean very different amounts of traffic depending on how fast each user clicks. This lesson shows
exactly how users turn into requests per second, and checks Little's Law on a real run.

## The script
`load/k6/course/02-ten-users-thinking.js`:

```javascript
export const options = {
  vus: 10,          // ten virtual users, all running at once
  duration: '30s',  // keep going for 30 seconds
};

export default function () {
  const response = http.get('http://localhost:8080/actuator/health');
  check(response, { 'status is 200': (r) => r.status === 200 });
  sleep(1); // think time: a real user reads the page before clicking again
}
```

New ideas:
- **`vus: 10` + `duration`**: 10 users loop continuously for 30 s, instead of a fixed number of
  iterations.
- **Think time (`sleep(1)`)**: real people don't click non-stop. Each user waits 1 s between requests.

## Predict first
Each user's loop takes: request (~a few ms) + sleep (1 s) ≈ **1.003 s**.
Little's Law, rearranged for throughput:

```
throughput = concurrency ÷ time per loop = 10 users ÷ 1.003 s ≈ 9.97 RPS
```

Over 30 s: ≈ **300 requests**.

## Run it
```bash
scripts/k6.sh course/02-ten-users-thinking.js
```

What this laptop printed:
```
checks_succeeded...: 100.00% 300 out of 300
http_req_duration..: avg=2.93ms min=904.9µs med=2.95ms max=6.69ms p(90)=3.61ms p(95)=3.97ms
http_req_failed....: 0.00%  0 out of 300
http_reqs..........: 300    9.961866/s
iteration_duration.: avg=1s  ...
vus................: 10
```

**Predicted 9.97 RPS and 300 requests. Measured 9.96 RPS and 300 requests.** The law held.

## What to take from this
**In this kind of test, users decide the throughput, not the server.** k6 only sends a new
request after the previous one returns, plus the think time. Ten users at one click a second give
10 RPS whether the server could do 10 or 10,000.

This kind of load generator is called a **closed model**: a fixed set of users, each waiting for its
answer before asking again. It answers "how does the system feel for N users?". It does **not**
answer "what happens at 1,000 RPS?". For that you need the next lesson.

There's also a catch. If the server slows down, a closed model **automatically sends less**: each
user is stuck waiting, so fewer requests go out. That's a bit like a polite crowd and unlike real
traffic. Lesson 07 shows why it's a problem.

## A curious detail
The median latency here (2.95 ms) is **higher** than in lesson 05 (0.47 ms), even though this load is
light. Light, spread-out load can be slower per request than back-to-back requests. One likely reason
is that between requests the CPU and caches go "cold" (cores drop into power-saving states). Treat it
as a reminder: **don't guess, measure**, and compare only runs with the same traffic shape.

## Exercise
1. With `vus: 50` and `sleep(2)`, roughly what RPS do you predict? Write it down, then run it.
2. Remove the `sleep(1)` entirely, keep `vus: 10`. What decides the throughput now?

<details><summary>Answers</summary>

1. Each loop ≈ 2 s, so 50 ÷ 2 ≈ **25 RPS**.
2. Only the request latency. Each user fires its next request the moment the last one returns, so
   throughput = 10 ÷ latency. At ~1 ms that's several thousand RPS, and now **the server**
   (or k6 itself) decides the throughput. Don't run that on the stack without a reason: it's a stress
   test, not a smoke test.
</details>
