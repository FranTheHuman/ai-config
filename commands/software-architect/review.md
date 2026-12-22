---
description: Review system architecture against NFRs and best practices
argument-hint: "[architecture description or file path]"
---

# /software-architect:review — Architecture Review

Review a system architecture against `~/.claude/skills/software-architect/SKILL.md`.

## Instructions

1. Read the skill.
2. Read the architecture description or relevant files.
3. Evaluate:
   - NFR coverage (scalability, latency, availability, security, cost, operability)
   - Technology choices and ADRs
   - Failure modes and resilience
   - Data ownership and consistency
   - Anti-patterns (over-engineering, distributed monolith, no ADRs)
4. Output gaps and concrete recommendations.
