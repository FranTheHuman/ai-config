---
description: Diagnose Scala compilation errors, runtime exceptions, deadlocks, or OOMs
argument-hint: "[stacktrace, compiler error, or file path]"
---

# /scala:diagnose — Diagnose Scala Issues

Diagnose Scala runtime or compiler failures using `~/.claude/skills/scala-expert/SKILL.md`.

## Instructions

1. Read `~/.claude/skills/scala-expert/SKILL.md` (and `reference-ecosystems.md` / `reference-versions.md` as needed).
2. State `scalaVersion` and runtime from build config.
3. If the full stacktrace or compiler error is missing, ask for it.
4. Check common root causes:

| Symptom | Typical Cause |
|---------|---------------|
| `NoSuchElementException` / `UnsupportedOperationException` | Partial function (`.head`, `.get`, `.reduce` on empty) |
| `NullPointerException` | Unwrapped Java interop or abstract `val` initialization order |
| `StackOverflowError` | Non-tail-recursive call on large input (missing `@tailrec`) |
| Deadlock / starvation | Blocking I/O on compute pool, CPU loop on virtual thread without `cede()`, or non-interruptible `java.io` read |
| Slow throughput / OOM | Unbounded `.toList`/`.collect()`, `Future` serialized inside `for`, `List` O(n) ops |
| `No given instance` / implicit divergence | Missing/ambiguous implicit, missing explicit type on `given`/`implicit` |
| `NotSerializableException` (Spark/Akka) | Closure capturing non-serializable outer class/service |
| `unknown event: sbt/clientJob` | Outdated sbt runner with sbt 2 project |

## Output Structure
- **Root Cause** (with exact file:line)
- **Why it happens** (JVM / compiler / runtime model)
- **Fix** (minimal compilable patch)
- **Prevention** (compiler flag or pattern to prevent recurrence)
