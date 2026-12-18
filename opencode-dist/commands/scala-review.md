---
description: Review Scala code for correctness, FP discipline, concurrency, and performance
argument-hint: "[path/to/File.scala or package]"
---

# /scala:review — Scala Code Review

Review the Scala code at the specified path (or current file). Apply all rules from
`~/.claude/skills/scala-expert/SKILL.md` strictly.

## Instructions

1. Read `~/.claude/skills/scala-expert/SKILL.md`.
2. Read `build.sbt` / `build.mill` / `project.scala` / `pom.xml` and **state `scalaVersion` + detected runtime** (Direct-style/Ox, Cats Effect, ZIO, Akka/Pekko, Spark, plain). Review against that floor only.
3. If an ecosystem runtime is present, also read `~/.claude/skills/scala-expert/reference-ecosystems.md`.
4. Read target file(s). If no path is given, ask which file to review.
5. Check in order:
   - Version/syntax compliance (no Scala 3 syntax on 2.x; no 3.8+ on 3.3 LTS)
   - Safety: `null`, `return`, partial functions (`.head`/`.get`/`.reduce`), non-`@tailrec` recursion
   - State & concurrency: class-level `var`, blocking compute pools, sequentialized `Future`, escaped `Resource`, raw `Thread`
   - Domain modeling & errors: raw primitives, `Boolean` flags, thrown exceptions / `require` for domain validation
   - Performance: unbounded `.toList`/`.collect()`, `.size == 0`, `Array == Array`, intermediate allocations
   - Public explicit return types & compiler warning hygiene
6. Output in the structure below.

## Output Structure

### Summary
Scala **x.y.z** · Runtime: `<detected>`. One sentence on overall quality.

### Issues

Group by severity (`[CRITICAL]`, `[WARNING]`, `[SUGGESTION]`):

```
[SEVERITY] Short title
Location: File.scala:lineNumber
Problem:  What is wrong and why it matters.
Fix:      Corrected Scala snippet (matching project version/style).
```

### Verdict
- ✅ Approved — no critical or warning issues
- ⚠️ Approved with warnings — warnings present, no criticals
- ❌ Blocked — one or more critical issues must be fixed before merge
