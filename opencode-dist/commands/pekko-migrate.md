---
description: Migrate an Akka 2.6 project to Apache Pekko
argument-hint: "[path/to/project]"
---

# /pekko:migrate — Akka 2.6 to Pekko Migration

Migrate an Akka 2.6 project to Apache Pekko using `~/.claude/skills/pekko-expert/SKILL.md`.

## Instructions

1. Read the skill.
2. Inspect `build.sbt` / `pom.xml` for Akka dependencies and versions.
3. Apply the migration checklist:
   - `com.typesafe.akka` → `org.apache.pekko`
   - `akka.*` imports → `org.apache.pekko.*`
   - `akka.*` config → `pekko.*`
   - ports 2552/25520 → 7355/17355
   - Alpakka → Pekko Connectors
   - serializer configuration
4. Produce diff summary and verification steps (compile, test, run).
