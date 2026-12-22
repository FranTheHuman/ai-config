---
description: Design a Pekko-based component or agentic backend integration
argument-hint: "[describe use case and constraints]"
---

# /pekko:design — Design with Pekko

Design a Pekko architecture following `~/.claude/skills/pekko-expert/SKILL.md`.

## Instructions

1. Read the skill.
2. Gather: scale, distribution needs, state model, external integrations, agentic patterns (MCP/A2A).
3. Choose components from the decision table:
   - actor / stream / HTTP / gRPC / cluster sharding / persistence / projections.
4. Output: component diagram (Mermaid), message protocols, config snippets, risks.
