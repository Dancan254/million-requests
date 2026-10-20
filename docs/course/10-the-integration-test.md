# 10 — The integration test

## Why a performance lab still needs tests
Load runs answer "how fast?". Tests answer "does it work?". If a lab block's endpoint is broken, a
load run will happily measure how fast it fails. A passing test before every run means the numbers
are about working code.

## What runs
```bash
./mvnw test
```

| File | Role |
|------|------|
| `TestcontainersConfiguration` | Declares a `postgres:18-alpine` container as a Spring `@Bean` |
| `BaseIntegrationTest` | Starts the full app on a random port with that container. Every integration test extends it |
| `MillionRequestsApplicationIntegrationTest` | Calls `/actuator/health/readiness` and expects 200 |
| `junit-platform.properties` | Lets tests use constructor injection without `@Autowired` |

## How Testcontainers works
1. Before the Spring context starts, Testcontainers starts a real Postgres in Docker on a random port.
2. `@ServiceConnection` hands that container's URL, username and password to Spring Boot. No
   `application-test.yml`.
3. The app starts as it would in production: Hikari connects, Flyway runs migrations, Hibernate
   validates the schema.
4. Spring caches the context and its container, so further test classes reuse them instead of
   starting a new one.

Why a `@Bean` and not a `static @Container` field? With a static field, JUnit stops the container
after the first test class, but Spring keeps the cached context that still points to it. The second
test class then fails with `Connection refused`. As a `@Bean`, the container lives exactly as long as
the context.

Why a real Postgres and not H2 or a mock? The lab's experiments depend on how Postgres behaves:
connection limits, query plans, locks. A fake database would test a different system.

## What the test proves, and what it doesn't
**It proves:** the app starts against a real Postgres 18. Flyway connects and migrates, Hibernate's
`validate` passes, Tomcat serves HTTP, and the readiness probe reports ready.

**It doesn't prove:** that Postgres is reachable **right now**. We checked this on the running stack:

| Postgres stopped | Response |
|------------------|----------|
| `/actuator/health` | **503**, the `db` check fails |
| `/actuator/health/readiness` | **200**, still "ready" |

Spring Boot's readiness group doesn't include the database check by default. The probe only means
"the app finished starting". That's why the test is named
`should_report_ready_when_application_starts`, not "…when postgres is reachable". A test name is a
claim, and it should claim only what the test checks.

The same applies to the Compose health check, which also uses readiness. It holds the app back until
startup is done (which needed Postgres), but it won't notice Postgres going away later. Phase 1
block 6 (killing a replica behind nginx) is where that difference starts to matter.

## Where tests grow next
Each lab block adds the tests it needs, for example the cache block tests that a cache hit doesn't
touch the database. Writing them is the job of the `spring-testing` skill.

## Exercise
You want a test that fails when Postgres is unreachable. Which endpoint should it call, and why not
the readiness probe?

<details><summary>Answer</summary>

`/actuator/health`, which includes the `db` check and returns 503 when Postgres is down. Readiness
only reports that startup finished, and stays 200 (measured in this lesson).
</details>
