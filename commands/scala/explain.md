---
description: Explain Scala concepts, patterns, compiler features, or code in context
argument-hint: "[concept, pattern, or path/to/File.scala]"
---

# /scala:explain — Explain Scala Concepts or Code

Explain a Scala concept, type-system feature, ecosystem pattern, or specific file using `~/.claude/skills/scala-expert/SKILL.md`.

## Instructions

1. Read `~/.claude/skills/scala-expert/SKILL.md` (and `reference-versions.md` / `reference-ecosystems.md` if relevant).
2. If a file path is provided, read it and explain that specific code in the context of the project's `scalaVersion` and runtime.
3. Keep explanations crisp: **What it is**, **How it works on the JVM / at runtime**, **Idiomatic example** (matching the repo's Scala version), and **Common pitfalls**.
