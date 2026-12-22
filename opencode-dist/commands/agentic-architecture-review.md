---
description: Review an existing agentic system for anti-patterns and simplifications
argument-hint: "[path/to/code or description]"
---

# /agentic-architecture:review — Review Agentic System

Review an LLM-driven workflow for anti-patterns.

## Instructions

1. Read `~/.claude/skills/agentic-architecture/SKILL.md`.
2. Inspect flow, tools, memory, loops, decision points.
3. Check for:
   - Agent used where a rule/function suffices
   - No guardrails / max iterations
   - Unbounded tool calls or cost
   - Black-box routing
   - Premature multi-agent
4. Propose simplifications and mitigations.
