# Apache Pekko version gates

Use this file when `pekkoVersion` or an upgrade is in play.

## Current lines

| Pekko | Recommended | Scala | JDK | Notes |
|-------|-------------|-------|-----|-------|
| **1.3.x** | 1.3.0-M1 / latest milestone | 2.13, 3.3 | 11+ (21 recommended) | Current development line; aligns with Scala 3.3 LTS |
| **1.2.x** | 1.2.0+ | 2.12, 2.13, 3.3 | 8+ (17 recommended) | Stable line; broad compatibility |
| **1.1.x** | 1.1.2+ | 2.12, 2.13, 3.3 | 8+ | Mature stable line |
| **1.0.x** | 1.0.3 | 2.12, 2.13 | 8+ | First stable release; prefer newer |

## Version-specific gates

### Pekko 1.3

- Adds Scala 3.3 first-class support improvements.
- Typed actors API stable; Classic remoting is deprecated.
- Artery remoting default; port 17355.
- Pekko HTTP release line may still be 1.2.x; verify compatibility matrix.

### Pekko 1.1 / 1.2

- Supports JDK 8 minimum, but JDK 17/21 is recommended for Loom/virtual-thread benefits.
- Scala 2.12 still supported.
- Pekko Persistence R2DBC and DynamoDB plugins available.

### Pekko 1.0

- First stable release; mostly Akka 2.6.19 parity.
- Some plugins were still catching up; prefer 1.2+ for new projects.

## Dependency coordinates

```scala
// BOM (recommended)
"org.apache.pekko" %% "pekko-bom" % PekkoVersion % "import"

// Core
"org.apache.pekko" %% "pekko-actor-typed" % PekkoVersion
"org.apache.pekko" %% "pekko-actor-testkit-typed" % PekkoVersion % Test
"org.apache.pekko" %% "pekko-stream" % PekkoVersion
"org.apache.pekko" %% "pekko-stream-testkit" % PekkoVersion % Test

// Cluster
"org.apache.pekko" %% "pekko-cluster-typed" % PekkoVersion
"org.apache.pekko" %% "pekko-cluster-sharding-typed" % PekkoVersion
"org.apache.pekko" %% "pekko-cluster-singleton" % PekkoVersion
"org.apache.pekko" %% "pekko-distributed-data" % PekkoVersion

// Persistence
"org.apache.pekko" %% "pekko-persistence-typed" % PekkoVersion
"org.apache.pekko" %% "pekko-persistence-testkit" % PekkoVersion % Test

// HTTP / gRPC (separate release line)
"org.apache.pekko" %% "pekko-http" % PekkoHttpVersion
"org.apache.pekko" %% "pekko-http-spray-json" % PekkoHttpVersion
"org.apache.pekko" %% "pekko-grpc-runtime" % PekkoGrpcVersion

// Connectors (separate release line)
"org.apache.pekko" %% "pekko-connectors-kafka" % PekkoKafkaVersion

// Management
"org.apache.pekko" %% "pekko-management" % PekkoManagementVersion
```

## Build tool notes

- sbt 1.10+ or sbt 2.
- For Scala 3.3 use `3.3.x` LTS; do not mix Scala 3.4+ experimental features.
- For cross-compilation, the lowest Scala version is the safe floor for shared `src/main/scala`.
