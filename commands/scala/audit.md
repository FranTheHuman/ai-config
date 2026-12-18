---
description: Read-only Scala audit for performance, anti-patterns, recursion safety, and 2→3 modernization
argument-hint: "[path/to/File.scala or directory]"
---

# /scala:audit — Scala Performance & Modernization Audit (Read-Only)

Perform a **read-only, suggestive** full-file audit (inspired by `scala-code-optimizer` and `nrinaudo/scala-best-practices`). Do **not** modify files until the user approves.

## Instructions

1. Read `~/.claude/skills/scala-expert/SKILL.md` and `reference-versions.md` (plus `reference-ecosystems.md` if an effect/streaming/Spark runtime is present).
2. State `scalaVersion` and runtime from build config.
3. Read the entire target file(s) in full — do not audit isolated lines out of context.
4. Report findings grouped by category with `File.scala:line` citations and risk level:
   - **Performance & Memory**: unbounded materialization (`.toList`/`.collect()`), `.size == 0`, `List` append `:+` / `.last`, boxing in hot loops, unnecessary intermediate collections, Spark UDFs/shuffles, virtual thread CPU starvation.
   - **Recursion & Safety**: non-`@tailrec` recursion, partial functions, `null`, `return`, `Array ==`, `NaN ==`.
   - **Concurrency & Resources**: serialized `Future`s, blocking compute pools, leaked `Resource`s, unmanaged threads, non-interruptible `java.io` reads.
   - **Modernization (only if relevant to target Scala line)**: Scala 2→3 migration blockers (macros, implicits, `sealed trait` → `enum`, `AnyVal` → `opaque type`, `: @unchecked` → `runtimeChecked` on ≥3.8).
5. End with a prioritized action plan (Quick Wins vs Deeper Refactors).
