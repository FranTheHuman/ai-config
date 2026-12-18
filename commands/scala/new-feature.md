---
description: Implement a Scala feature with type-safe domain modeling and zero warnings
argument-hint: "[feature description]"
---

# /scala:new-feature — Implement a Scala Feature

Implement a new Scala feature following `~/.claude/skills/scala-expert/SKILL.md`.

## Instructions

1. Read `~/.claude/skills/scala-expert/SKILL.md` (and `reference-ecosystems.md` for the repo's runtime; `reference-versions.md` if greenfield or version-sensitive).
2. Read `build.sbt` / `build.mill` / `project.scala` / `pom.xml` and **state `scalaVersion`, build tool (sbt 1/2), and runtime**.
3. Scan existing packages to match naming, visibility, brace style, error ADT conventions, and test framework.
4. Design first:
   - Domain types (`opaque type`/newtype, `enum`/ADT, smart constructors returning `Either`)
   - Explicit dependencies (`Clock`, `Random`, `UUID`, repositories)
   - Concurrency & resource scope (matching the project's runtime — never raw threads)
5. Write complete, compilable Scala with explicit return types on public members and targeted unit tests (1 scenario per test).
6. Remind to run `sbt scalafmtAll` and compile with zero warnings.
