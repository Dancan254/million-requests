# ADR-0001 — One Spring MVC app as the lab harness, split later

- Status: Accepted
- Date: 2026-10-18

## Context
The roadmap moves phase by phase. Phases 0, 1 and 3 change one variable at a time on the same Spring
MVC app (pool size, cache, retries, thread model, GC). Phase 2 compares different stacks (WebFlux, raw
Netty/Vert.x, GraalVM native), which can't share one deployable.

## Decision
Start with a single-module Spring MVC app, packaged by feature (one package per lab block) plus
`shared/`. Every experiment is a config or profile change on this app, run in the pinned Docker
Compose stack. When Phase 2 needs other stacks, move to a multi-module build with sibling modules.

## Consequences
- + Phases 0–1 need no build plumbing, and every run differs from the last only by its config.
- + One harness (Compose, dashboard, k6/wrk2 scripts) serves every later stack unchanged.
- − Phase 2 brings a restructuring step. Accepted: doing it now would be guessing at modules we
    don't need yet.
