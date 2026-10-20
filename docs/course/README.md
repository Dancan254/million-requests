# Load Testing from Zero

A small course that starts from "what is load testing?" and ends with you running honest experiments
on this lab. No prior performance experience needed. You should know Java and be able to run a
terminal command.

Each lesson explains **why** before **how**, uses numbers measured on this laptop, and ends with a
short exercise (answers hidden under each question).

## Module 1 — Foundations (no tools yet)
| # | Lesson | Big idea |
|---|--------|----------|
| 01 | [What is load testing?](01-what-is-load-testing.md) | Software that works for one user can fail for a thousand |
| 02 | [Five words you need](02-five-words.md) | Request, latency, throughput, concurrency, errors, and the law that ties them together |
| 03 | [Latency is a distribution](03-latency-is-a-distribution.md) | Averages lie. Percentiles don't |
| 04 | [Why systems slow down](04-why-systems-slow-down.md) | Everything is a queue, and queues explode near 100% busy |

## Module 2 — Your first tests (hands-on)
| # | Lesson | Big idea |
|---|--------|----------|
| 05 | [Your first load test](05-your-first-load-test.md) | One user, ten requests, every line of the output explained |
| 06 | [More users](06-more-users.md) | Virtual users, think time, and watching Little's Law come true |
| 07 | [Fixed rate and the lie most tools tell](07-fixed-rate-and-coordinated-omission.md) | Open vs closed load, coordinated omission, k6 vs wrk2 |

## Module 3 — The lab
| # | Lesson | Big idea |
|---|--------|----------|
| 08 | [The harness](08-the-harness.md) | Keep everything fixed except the one thing you're testing |
| 09 | [Reading the dashboard](09-reading-the-dashboard.md) | The load generator says what happened. The dashboard says why |
| 10 | [The integration test](10-the-integration-test.md) | Prove it works before you measure how fast it works |

## Module 4 — The method
| # | Lesson | Big idea |
|---|--------|----------|
| 11 | [What counts as a result](11-what-counts-as-a-result.md) | RPS alone is not a result |
| 12 | [Running an experiment](12-running-an-experiment.md) | Predict, measure, log, fix, re-run |

After lesson 12 you're ready for Phase 1 of the roadmap. Each Phase 1 block gets its own lesson in this
folder as we build it.

## Before you start
```bash
export DOCKER_CONTEXT=default
docker compose up -d --build --wait     # starts the app, Postgres and Grafana
curl localhost:8080/actuator/health     # should print {"status":"UP"}
```
