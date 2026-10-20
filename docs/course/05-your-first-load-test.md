# 05 — Your first load test

## Why start this small
The first test of any setup is a **smoke test**: barely any load, just enough to prove the pieces
connect. If 10 requests fail, 10,000 will too, and you'll have wasted a long run finding out. Small
first, every time.

## The tool: k6
k6 is a load generator. You describe the traffic in a short JavaScript file, and k6 sends it and
reports the results. It runs in a Docker container here, so there's nothing to install.

## The script
`load/k6/course/01-one-user.js`:

```javascript
import http from 'k6/http';
import { check } from 'k6';

export const options = {
  vus: 1,          // one virtual user
  iterations: 10,  // run the function below 10 times in total, then stop
};

export default function () {
  const response = http.get('http://localhost:8080/actuator/health');
  check(response, { 'status is 200': (r) => r.status === 200 });
}
```

Three ideas:
- **Virtual user (VU)**: a simulated client. It runs the `default function` in a loop, one call after
  another.
- **Iteration**: one run of that function. Here, one iteration = one request.
- **check**: an assertion on the response. A failed check doesn't stop the test; k6 counts it.

## Run it
```bash
export DOCKER_CONTEXT=default
docker compose up -d --build --wait      # if the stack isn't running yet
scripts/k6.sh course/01-one-user.js
```

`scripts/k6.sh` starts k6 in a container pinned to its own CPU cores (lesson 08), and saves the
machine's details plus the results to `results/runs/<timestamp>-01-one-user/`.

## Read the output, line by line
What this laptop printed:

```
checks_succeeded...: 100.00% 10 out of 10        ①
✓ status is 200

http_req_duration..: avg=526.93µs min=225.34µs med=471.13µs max=1.13ms p(90)=783.55µs p(95)=960.12µs   ②
http_req_failed....: 0.00%  0 out of 10          ③
http_reqs..........: 10     1454.21125/s         ④

iteration_duration.: avg=668.83µs ...            ⑤
iterations.........: 10     1454.21125/s

data_received......: 2.0 kB 294 kB/s             ⑥
data_sent..........: 850 B  124 kB/s
```

① **Checks**: all 10 responses were 200. If this isn't 100%, stop and find out why before
  anything else.

② **http_req_duration** is the **latency** (lesson 02). It's shown as a distribution (lesson 03):
  - `med=471µs`: the median request took under half a millisecond
  - `p(90)`, `p(95)`: the slower end
  - `avg` is printed by default. We read `med` and the percentiles instead.

③ **http_req_failed**: the **error rate**. 0%.

④ **http_reqs**: 10 requests, and k6 reports **1,454 per second**. Is that our throughput? **No.**
  10 requests finished in about 7 ms, and k6 scaled that up to "per second". A test that short has
  no meaningful throughput. Throughput needs a run long enough to be steady (minutes, not
  milliseconds). An impressive number from a run that's too short is a classic mistake.

⑤ **iteration_duration**: a whole loop of the function, slightly longer than the request itself
  (k6's own overhead).

⑥ **data**: bytes on the wire. Ignore it for now. It matters in Phase 3 (payload size).

## What this test proved
- k6 can reach the app ✔
- The app answers correctly ✔
- One request takes roughly 0.2–1 ms on this machine ✔

What it didn't prove: anything about behaviour under load. One user never competes with anyone
(lesson 01). That's the next lesson.

## Exercise
1. Change `iterations` to 100 and run again. Does the median move much? Does the max?
2. Change the URL to `http://localhost:8080/does-not-exist` and run it. What do `checks` and
   `http_req_failed` show?

<details><summary>What to expect</summary>

1. The median should stay roughly the same. The max will likely grow: more requests means more
   chances to catch a slow one, which is why the tail needs many samples to measure.
2. The check fails for every request (the status is 404), and `http_req_failed` reports 100%. k6
   counts any 4xx/5xx as failed by default. The test keeps running anyway. Failures don't stop it,
   so **always read these two lines first**.
</details>
