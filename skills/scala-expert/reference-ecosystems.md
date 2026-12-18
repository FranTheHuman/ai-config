---
name: scala-expert-ecosystems
description: >
  Evidence-led Scala ecosystem playbooks: Direct-style (Ox + Tapir + Magnum),
  Cats Effect / Typelevel (IO, Resource, Cats MTL, Weaver), ZIO (runtime, ZLayer,
  ZStream, ZIO HTTP), Akka/Pekko (Streams, Typed), and Apache Spark. Load only
  the section matching the repository's actual dependencies and imports.
---

# Scala Ecosystem Playbooks (Evidence-Led)

**Rule:** Inspect `build.sbt` / imports / tests first. Load **only** the playbook
that matches the repository's actual boundary. Never introduce Cats Effect, ZIO,
Ox, or Akka into a repo that uses another runtime unless the user asks for an
architecture comparison or greenfield choice.

---

## 1. Direct-Style Scala (Ox + Tapir Sync + Magnum)

**Repository signals:** `com.softwaremill.ox`, `sttp.tapir` (sync / `Identity`),
`NettySyncServer`, `OxApp`, `com.augustnagro::magnum`, JDK 21+ virtual threads.

- **Structured concurrency (`ox.*`)**:
  - Always use `supervised`, `fork`, `par`, `Flow`, `Channel`, `Actor` — never raw `Thread`, `ExecutorService`, locks, or lifecycle flags.
  - Prefer a local `supervised` scope per request/job; return the fork's result, **never** return an object owning running forks.
  - Use narrowest capability: `(using ResourceScope)` for resource-only factories; `(using Ox)` only when forking concurrency.
  - Use `useInScope` / `useCloseableInScope` for resource lifecycle.
- **CPU-bound work on virtual threads**: Virtual threads are not preempted on carrier threads — wrap long CPU loops in `computeIntensive` or call `cede()`.
- **Subprocesses & classic `java.io` streams**: Cancellation does **not** interrupt blocked pipe/socket reads. Close/destroy the subprocess or stream in the scope body's `finally` (never `releaseAfterScope`), drain stderr, and consider `abandonOnInterruptReads` when closing cannot unblock.
- **Error handling**: Use Ox `either { ... }` + `.ok()` with a typed `Fail` ADT (no exceptions for domain errors).
- **Tapir (sync)**: Wire endpoints with `.handle` / `.handleSecurity` / `.handleSuccess` (using `Identity` effect) — **never** `.serverLogic*` (requires an effect wrapper).
- **Readability**: Use `.pipe` / `.tap` (`import ox.*` in Ox projects, or stdlib `import scala.util.chaining.*` on any Scala 2.13+/3 project) to remove single-use intermediate `val`s when intent stays clear.
- **Deep use-case chapters (VirtusLab/scala-skill)**: When working on Tapir auth/OpenAPI/JSON/SOAP, Magnum SQL, Kafka `KafkaFlow`, PureConfig, MacWire, or OTel in Direct-style, fetch the exact raw chapter on demand (never summarized):
  `https://raw.githubusercontent.com/virtuslab/scala-skill/refs/heads/master/direct-style-scala/skills/direct-style-scala/`
  (e.g. `100-resource-management.md`, `150-shared-state-across-threads.md`, `170-subprocesses-and-external-streams.md`, `180-domain-modeling.md`, `200-error-handling.md`, `310-http-server-configuration.md`, `400-sql-persistence.md`, `420-kafka-streaming.md`, `500-testing-http-endpoints.md`).

---

## 2. Cats Effect & Typelevel Stack (`IO`, `Resource`, `fs2`, `http4s`, Cats MTL)

**Repository signals:** `cats.effect.*`, `fs2.*`, `org.http4s.*`, `cats.mtl.*`, `weaver.*`.

- **Effect suspension**: Suspend all side effects and non-determinism (`IO.delay`, `Clock[F].realTime`, `UUIDGen[F].randomUUID`). Never perform side effects outside `IO`/`F[_]`.
- **Minimal capability (Tagless Final)**: Constrain `F[_]` to the smallest type class needed (`Monad`, `Temporal`, `Concurrent`, `Async`, `Clock`) — avoid demanding `Async[F]` when `Sync[F]` or pure code suffices.
- **Blocking & interop**: Wrap blocking JVM/JDBC/file calls in `IO.blocking` or `IO.interruptible`. Bridge callbacks/legacy code with `Dispatcher`, never `unsafeRunSync()` inside production `IO` flows.
- **Resource lifecycle (`Resource[F, A]`)**: Model files, pools, HTTP clients, sockets, and `AutoCloseable` with `Resource.make` / `Resource.fromAutoCloseable`. Never let a handle escape `.use { ... }`; ensure finalizers are cancellation-safe.
- **Typed errors (Cats MTL)**: Use `Raise[F, DomainError]` and `Handle[F, DomainError]` with domain ADTs/enums. Keep pure `Either` at parsing/validation borders; avoid `EitherT` transformer stacks or nested `IO[Either[...]]` deep in the effectful core.
- **Streams (`fs2`)**: Preserve pull-based backpressure; never `.compile.toList` on unbounded streams.
- **Testing**:
  - Use `TestControl` for deterministic time/concurrency tests.
  - **Weaver (`weaver-cats`)**: Compose suites around `Expectations` and managed `Resource` (`IOSuite`). Never mix ScalaTest assertions or commit `.only` markers.

---

## 3. ZIO Stack (`ZIO`, `ZLayer`, `ZStream`, ZIO HTTP)

**Repository signals:** `zio.*`, `zio.stream.*`, `zio.http.*`, `zio.test.*`.

- **Live signature check**: ZIO and ZIO HTTP v3 APIs evolve across minors — verify current signatures against `zio.dev` docs before inventing or guessing method names.
- **Typed error & environment channels (`ZIO[R, E, A]`)**: Put recoverable domain errors in `E` (typed ADT), defects in the fiber cause (`die`), and dependencies in `ZLayer` (`R`).
- **Resources & concurrency**: Use `ZIO.acquireRelease` + `Scope` (wired via `ZLayer.scoped`), `ZIO.foreachPar` with bounded parallelism (`withParallelism`), `Queue`/`Hub`, and `STM` for transactional shared state — never raw locks/threads.
- **Blocking**: Offload blocking calls with `ZIO.attemptBlocking` / `ZIO.attemptBlockingInterrupt`.
- **ZIO HTTP v3**: Prefer typed `Endpoint` + `Schema` codecs + `Routes` over untyped string routing when the codebase uses v3 endpoints.
- **Testing**: Use `ZIOSpecDefault`, `TestClock`, `TestRandom`, and shared `ZLayer`s.

---

## 4. Akka / Pekko (Scala Classic/Typed, Streams, Persistence)

**Repository signals:** `org.apache.pekko.*` or `akka.actor.typed.*`, `akka.stream.*`.  
*(Note: for **Akka Agentic Platform SDK (Java)**, use `akka-sdk` skill instead.)*

- **Streams (Akka / Pekko Streams)**:
  - Trace the full topology (`Source` → `Flow` → `Sink`) and materialized values (`Mat`).
  - Preserve reactive backpressure; bound async boundaries (`mapAsync(parallelism)`), never unbounded buffers.
  - Define explicit supervision/recovery (`Supervision.Decider`, `recoverWithRetries`, `RestartSource`) and test with Streams `TestKit` (`TestSource`/`TestSink`).
- **Typed Persistence / CQRS-ES**:
  - Keep domain state and event handlers (`eventHandler`) 100% pure — no I/O, no side effects.
  - Plan event schema evolution (Protobuf / Jackson manifests) from day one; never break deserialization of persisted events.
  - Never block the actor dispatcher; isolate blocking I/O on a dedicated dispatcher.

---

## 5. Apache Spark (Scala Big Data)

**Repository signals:** `org.apache.spark.sql.*`, `SparkSession`, `Dataset`, `DataFrame`.

- **Prefer DataFrame / columnar expressions over RDDs & typed lambdas**: Catalyst optimizer + Tungsten whole-stage codegen beat raw RDDs on both speed and memory. Inside `Dataset[T]`, typed lambdas (`.filter(x => ...)`, `.map(x => ...)`) trigger JVM deserialization and block Catalyst pushdowns — use columnar `col(...)` / `functions.*` on hot paths and typed `Dataset[T]` at boundaries.
- **Avoid UDFs when built-ins exist**: Catalyst cannot optimize black-box Scala UDFs and they force JVM deserialization/boxing. Use `org.apache.spark.sql.functions.*` first.
- **Never `.collect()` large datasets on the driver**: Causes driver OOM. Write to sink, `.take(n)`, or aggregate before collecting.
- **Shuffle & skew hygiene**:
  - Broadcast small lookup tables (`broadcast(smallDf)`).
  - Avoid `groupByKey` on RDDs (use `reduceByKey`/`aggregateByKey`).
  - Watch partition count (`repartition` vs `coalesce`, AQE `spark.sql.adaptive.enabled=true`) and key skew.
- **Serialization**: Keep functions/objects passed to executors `Serializable` and avoid capturing outer non-serializable classes (like `SparkSession` or services) in closures.
- **Version lock**: Spark 3.x commonly pins Scala **2.12** or **2.13**; Spark 4.x targets **2.13** (check `build.sbt` before suggesting Scala 3).
