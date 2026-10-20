# 02 — Five words you need

## Why vocabulary first
Load-testing results get misread because people use these words loosely. "It handles 1,000 users" can
mean five different things. Pin down five words and every later lesson reads clearly.

## 1. Request
One call from a client to the server, and the server's response.
`GET /actuator/health` → `200 {"status":"UP"}` is one request.

## 2. Latency
**How long one request took**, from sending it to receiving the full response. Measured in
milliseconds (ms) or microseconds (µs; 1 ms = 1,000 µs).

Latency is what a single user feels.

## 3. Throughput
**How many requests finish per second.** Written **RPS** (requests per second).

Throughput is what the system as a whole delivers.

Latency and throughput are **different things**. A highway can carry 6,000 cars an hour (throughput)
while each car takes 30 minutes to get across (latency). Making the highway wider raises throughput but
doesn't make any one car faster.

## 4. Concurrency
**How many requests are in progress at the same moment**: sent, but not yet answered.

Not the same as "users". A user who is reading a page isn't sending a request at that moment. 1,000
users reading pages and clicking once every 10 seconds produce only about 100 requests per second.

## 5. Errors
Requests that didn't succeed: a 5xx status, a timeout, a refused connection. Always reported as a
**rate** (percentage of all requests).

Why it matters: errors are often **fast**. A server that instantly rejects everything has excellent
latency and huge throughput, and is useless. Never quote RPS without the error rate next to it.

## The law that ties them together
These three are linked by **Little's Law**:

```
concurrency = throughput × latency
```

Back to the coffee shop: 2 baristas are always busy (concurrency = 2), and each drink takes 1 minute
(latency = 1 min). Throughput = 2 ÷ 1 = **2 drinks per minute**. No more, however long the line gets.

The software version:

```
max throughput = how many can be served at once ÷ how long each one takes
```

A database pool with **10** connections, and a query that holds a connection for **50 ms**:

```
max throughput = 10 ÷ 0.050 s = 200 requests per second
```

Send 1,000 RPS at it and you still get 200. The other 800 wait in line, so their latency grows,
or they time out and count as errors.

You can calculate this **before** running anything. That's how every experiment in this lab starts: a
prediction you can check. In lesson 06 you'll watch the law hold on a real run.

## Exercise
1. A server handles 500 RPS, and each request takes 20 ms. How many requests are in progress on
   average?
2. Tomcat has 200 threads, and each request blocks its thread for 100 ms. What's the maximum RPS?
3. Your load test reports 50,000 RPS and 0.2 ms latency. What do you check before celebrating?

<details><summary>Answers</summary>

1. 500 × 0.020 = **10 concurrent requests**.
2. 200 ÷ 0.100 = **2,000 RPS**.
3. The **error rate**. Very fast and very many often means the server is rejecting requests instantly.
</details>
