# Decisions

## 2026-10-18 — Metrics pushed over OTLP every 5s into Grafana LGTM, not scraped by Prometheus

- **Choice:** `spring-boot-starter-opentelemetry` pushes Micrometer metrics to the LGTM container
  (which runs Prometheus inside) with `management.otlp.metrics.export.step: 5s`.
- **Rejected:** `micrometer-registry-prometheus` + a scraping Prometheus, as the roadmap lists.
- **Why:** One observability path for metrics, traces and logs; the same starter every project uses;
  LGTM already bundles Prometheus and Grafana.
- **What I expect to go wrong:** At high RPS the 5s push is extra allocation and network on the app's
  pinned cores, so it slightly lowers the measured ceiling. Histogram percentiles in Grafana will
  disagree with k6/wrk2 by a bucket width.
- **What would change my mind:** A run with metrics export off beating the same run with it on by more
  than run-to-run noise (~3%).
- **Reversibility:** Cheap. A dependency swap plus a dashboard query rename.
