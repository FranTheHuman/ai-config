---
description: Review Pekko code for namespace, blocking, shared state, and anti-patterns
argument-hint: "[path/to/file or directory]"
---

# /pekko:review — Pekko Review

Review Pekko code against `~/.claude/skills/pekko-expert/SKILL.md`.

## Instructions

1. Read `~/.claude/skills/pekko-expert/SKILL.md`.
2. Read the target file(s).
3. Check:
   - Version / dependencies / BOM.
   - No Akka (`com.typesafe.akka`) mixed with Pekko.
   - Config prefix `pekko.*`.
   - Remoting ports 7355 / 17355.
   - No blocking inside actors.
   - No shared mutable state.
   - Typed messages, immutable state.
   - Correct use of `context.ask` / `pipeToSelf`.
4. Output findings as `[CRITICAL]`, `[WARNING]`, `[SUGGESTION]`.
