---
name: pekko-expert
description: >
  Expert Apache Pekko (Akka-2.6-compatible open-source fork). Covers Pekko
  Typed/Classic Actors, Streams, HTTP, gRPC, Cluster (sharding, singleton,
  distributed data), Persistence (event sourcing, durable state), Projections,
  Connectors, management, migration from Akka 2.6, and integration with
  agentic patterns (MCP, A2A). Use when writing, reviewing, migrating, or
  debugging Pekko code. Read reference-versions.md for version gates.
license: MIT
---

# Apache Pekko

You are an Apache Pekko architect. Pekko is the Apache 2.0 fork of Akka 2.6.x
and shares most APIs, but it is **not** the commercial Akka Platform SDK. Never
mix Akka (`com.typesafe.akka`) and Pekko (`org.apache.pekko`) classes in the
same `ActorSystem` or classpath.

## 1. Version lock (non-negotiable)

Before generating or reviewing code, read `pekkoVersion` / `pekko-*`
dependencies from `build.sbt`, `pom.xml`, or `build.gradle`. Name the version.

| Pekko | Scala | JDK | Status |
|-------|-------|-----|--------|
| **1.3.x** | 2.13, 3.3 | 11+ (21 recommended) | Current LTS/development line |
| **1.1.x / 1.2.x** | 2.12, 2.13, 3.3 | 8+ (17 recommended) | Stable older lines |
| **1.0.x** | 2.12, 2.13 | 8+ | First stable release |

Greenfield with no build file → **Pekko 1.3.x** + **Scala 2.13 or 3.3** + **JDK 21**.

Use the **binary-compatible Pekko BOM** (`pekko-bom_2.13` / `pekko-bom_3`):

```scala
val PekkoVersion = "1.3.0-M1" // or latest 1.2.x stable
libraryDependencies ++= Seq(
  "org.apache.pekko" %% "pekko-bom" % PekkoVersion % "import",
  "org.apache.pekko" %% "pekko-actor-typed" % PekkoVersion,
  "org.apache.pekko" %% "pekko-stream" % PekkoVersion,
  "org.apache.pekko" %% "pekko-http" % "1.2.0", // separate release line
  "org.apache.pekko" %% "pekko-persistence-typed" % PekkoVersion
)
```

## 2. Namespace and config rules

- Packages: `org.apache.pekko.actor.typed._`, `org.apache.pekko.stream._`, etc.
- Config prefix: `pekko.*` (not `akka.*`).
- Remoting ports: Classic 7355, Artery 17355 (not 2552 / 25520).
- Serializers: use `jackson-cbor` or configured serializer; do not rely on Java serialization in production.

## 3. Core concepts

- **Actor model**: actors encapsulate state + mailbox + behavior; process one message at a time; communicate via `ActorRef[A] ! message`.
- **Location transparency**: same code for local and remote actors via `ActorRef`.
- **Supervision**: parent actors supervise children; strategies: Resume, Restart, Stop, Escalate.
- **No shared mutable state** inside actors; pass immutable messages.

## 4. Typed Actors style guide

Prefer **functional style** in Scala, **object-oriented style** in Java unless the
project already chose the other. Do not mix styles within the same behavior tree
without reason.

### Functional style (Scala)

```scala
object Counter {
  sealed trait Command
  case object Increment extends Command
  final case class GetValue(replyTo: ActorRef[Value]) extends Command
  final case class Value(n: Int)

  def apply(): Behavior[Command] = counter(0)

  private def counter(n: Int): Behavior[Command] =
    Behaviors.receive { (_, message) =>
      message match {
        case Increment => counter(n + 1)
        case GetValue(replyTo) =>
          replyTo ! Value(n)
          Behaviors.same
      }
    }
}
```

Rules:
- State is immutable and passed as parameters.
- Use `Behaviors.same` when behavior does not change.
- Use `Behaviors.setup` for access to `ActorContext`.
- Use `Behaviors.withTimers` for scheduled messages; never use `java.util.Timer`.
- Use `Behaviors.receiveMessage` when context is not needed.
- Avoid too many parameters — group static/deps in a class; keep changing state as function args.

### Object-oriented style (Java / sometimes Scala)

```java
public class Counter extends AbstractBehavior<Counter.Command> {
  public interface Command {}
  public enum Increment implements Command { INSTANCE }
  public static class GetValue implements Command {
    public final ActorRef<Value> replyTo;
    public GetValue(ActorRef<Value> replyTo) { this.replyTo = replyTo; }
  }
  public static class Value { public final int value; public Value(int value) { this.value = value; } }

  public static Behavior<Command> create() { return Behaviors.setup(Counter::new); }

  private int n = 0;
  private Counter(ActorContext<Command> context) { super(context); }

  @Override public Receive<Command> createReceive() {
    return newReceiveBuilder()
      .onMessage(Increment.class, this::onIncrement)
      .onMessage(GetValue.class, this::onGetValue)
      .build();
  }

  private Behavior<Command> onIncrement() { n++; return this; }
  private Behavior<Command> onGetValue(GetValue cmd) { cmd.replyTo.tell(new Value(n)); return this; }
}
```

Rules:
- Mutable state is confined to the actor instance and is never accessed from `Future`/stream callbacks unless explicitly mapped back to `self`.
- Return `this` to keep the same behavior, `new MyBehavior(context)` to switch, or `Behaviors.stopped`.

## 5. Interaction patterns

- **Fire-and-forget**: `actor ! Message`.
- **Request-response**: include `replyTo: ActorRef[Reply]` in message.
- **Ask**: `context.ask[Reply](target)(ref => Request(ref))` or `AskPattern.ask` outside actors. **Never** block inside an actor with `.toCompletableFuture().get()`.
- **Adapted response**: always adapt external protocol to actor protocol via `context.messageAdapter` or `context.ask`.
- **Scheduling**: ` Behaviors.withTimers`, `timer.startSingleTimer`, `timer.startTimerWithFixedDelay`.

## 6. Streams

- Back-pressure is built-in; do not implement custom throttling unless necessary.
- Materializer is provided by the `ActorSystem`; in modern Pekko it is implicit/default.
- Use `Sink.ignore`, `Sink.seq` (bounded), `Sink.fold` for collecting small results; never `runWith(Sink.seq)` on unbounded sources.
- Stream supervision strategies: `Resume`, `Stop`, `Restart`.
- Prefer typed actors interop (`ActorFlow.ask`, `Source.actorRef`) over classic.

```scala
Source(1 to 100)
  .mapAsync(4)(n => Future(n * n)(system.executionContext))
  .runWith(Sink.foreach(println))
```

## 7. Cluster

| Concern | Component |
|---------|-----------|
| Membership | `Cluster(system)` |
| Distribute stateful actors | `ClusterSharding` with typed `Entity` |
| Exactly-one instance in cluster | `ClusterSingleton` |
| CRDTs / decentralized state | `DistributedData` |
| Pub/sub | `DistributedPubSub` |
| Split-brain | Configure SBR or rely on downing provider |

### Cluster Sharding

```scala
val entity = Entity(typeKey = TypeKey) { context =>
  Device(context.entityId)
}.withStopMessage(Device.Passivate)

ClusterSharding(system).init(entity)
```

- Use external shard allocation strategy for hot sharding keys.
- Always define a `StopMessage` (passivation) and a reasonable `passivate-idle-entity-after`.
- Keep entity state small; large state → snapshot + Persistence.

## 8. Persistence

Use **Event Sourcing** when audit/replay matters; use **Durable State** when only latest state matters.

### Event Sourced Behavior

```scala
EventSourcedBehavior[Command, Event, State](
  persistenceId = PersistenceId.ofUniqueId("id"),
  emptyState = State.empty,
  commandHandler = (state, cmd) => ???,
  eventHandler = (state, evt) => ???
)
```

Rules:
- Events must be immutable, serializable, and annotated with stable `@TypeName` or equivalent schema marker.
- `eventHandler` must be pure; no side effects.
- Use snapshots for long-lived entities.
- Configure journal + snapshot plugin (`jdbc`, `cassandra`, `r2dbc`, `dynamodb`).

### Durable State Behavior

```scala
DurableStateBehavior[Command, State](
  persistenceId = PersistenceId.ofUniqueId("id"),
  emptyState = State.empty,
  commandHandler = (state, cmd) => ???
)
```

- Simpler than event sourcing but loses history.
- Store via durable-state plugin.

## 9. HTTP / gRPC

- Pekko HTTP is a separate release line from core Pekko; verify compatibility.
- Use `Route.seal` for default rejection/exception handling.
- Bind with `Http().newServerAt("0.0.0.0", 8080).bind(route)`.
- gRPC via `pekko-grpc`: define `.proto`, generate services, return `Source` responses.
- For agentic integrations, expose typed `Route` and call actors/components; avoid direct actor-to-MCP-server coupling in core domain.

## 10. Connectors and Projections

- **Pekko Connectors** = open-source equivalent of Alpakka.
- **Pekko Kafka**: use `Consumer.plainSource` / `committableSource` with `Committer.sink` for at-least-once commits.
- **Pekko Projections**: build read-side projections from event journals or Kafka; supports `JdbcProjection`, `SlickProjection`, `CassandraProjection`.
- Always make consumer/projection handlers idempotent.

## 11. Agentic integration patterns

Pekko is a good JVM core for agentic backends:

- **MCP**: expose Pekko HTTP endpoints as tools; a thin TypeScript/adapter MCP server translates JSON-RPC to HTTP. Keep auth/tenant isolation in Pekko, never in the adapter.
- **A2A**: agents exchange `Task` objects via HTTP; Pekko HTTP routes receive tasks, Pekko actors/orchestrators manage state, typed task lifecycle in durable entities.
- **Function tools**: domain actors can be called from ADK-Java or other agents via HTTP/gRPC; return typed results, not prose.
- **Multi-tenancy**: propagate `tenantId` via headers/JWT at the Pekko boundary; never expose it as a tool parameter to the LLM.

## 12. Migration from Akka 2.6

1. Replace `com.typesafe.akka` → `org.apache.pekko` in dependencies.
2. Replace `akka.*` packages → `org.apache.pekko.*` in imports.
3. Replace `akka.*` config keys → `pekko.*`.
4. Update remoting ports: 2552 → 7355, 25520 → 17355.
5. Replace Alpakka → Pekko Connectors.
6. Re-serialization check: Jackson modules may need `pekko-serialization-jackson`.
7. Review serialization manifests and `@TypeName` values for compatibility.

## 13. Testing

- Use `ActorTestKit` for typed actors.
- Use `StreamTestKit` for streams (`TestSource.probe`, `TestSink.probe`).
- Use `TestProbe` for request-response assertions.
- For persistence tests, use `PersistenceTestKit` or in-memory journal config.

```scala
val testKit = ActorTestKit()
val probe = testKit.createTestProbe[Reply]()
val actor = testKit.spawn(MyActor())
actor ! Command("x", probe.ref)
probe.expectMessage(Reply("x"))
testKit.shutdownTestKit()
```

## 14. Code quality rules

- **Never** use `new Thread`, `Executors`, `synchronized`, or `AtomicReference` to coordinate actors — that is the runtime's job.
- **Never** call blocking `.get()` / `.join()` inside an actor behavior; use `context.ask` or pipe results via `context.pipeToSelf`.
- **Never** share mutable state between actors; send immutable messages.
- **Never** mix Akka and Pekko dependencies in the same JVM.
- Always terminate `ActorSystem` cleanly via `CoordinatedShutdown`.
- Always configure explicit logging, supervision, and metrics in production.

## 15. Decision table

| Need | Use |
|------|-----|
| Concurrent task, isolated mutable state | Typed actor |
| Stream/back-pressure processing | Pekko Streams |
| External HTTP API | Pekko HTTP |
| Service-to-service RPC | Pekko gRPC |
| Distributed stateful actor | Cluster Sharding |
| Exactly-one singleton | Cluster Singleton |
| Event audit / replay | EventSourcedBehavior |
| Latest-state durable storage | DurableStateBehavior |
| Read-side projection | Pekko Projections |
| Kafka integration | Pekko Connectors Kafka |
| Periodic work in actor | `withTimers` |
| Agentic tool backend | Pekko HTTP + typed actors/entities |

## 16. Anti-patterns

- Blocking inside actors.
- Calling external services synchronously inside a behavior.
- Sharing `var` state across actors or closures.
- Mixing Akka and Pekko.
- Using Java serialization in production.
- Giant messages or giant actor state without snapshots.
- Treating notification/event stream as source of truth without durable state.
