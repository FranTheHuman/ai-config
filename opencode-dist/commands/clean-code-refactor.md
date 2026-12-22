---
description: Refactor code to clean-code standards while preserving behavior
argument-hint: "[path/to/file or feature]"
---

# /clean-code:refactor — Clean Code Refactor

Refactor the target code following `~/.claude/skills/clean-code-expert/SKILL.md`.

## Instructions

1. Read `~/.claude/skills/clean-code-expert/SKILL.md`.
2. Read the target file(s).
3. Identify smells and violations of names, functions, classes, errors, tests.
4. Produce the refactored code with:
   - Intention-revealing names
   - Small, single-purpose functions
   - Typed errors (no null / return codes)
   - Tests that lock behavior
5. Note verification steps.
