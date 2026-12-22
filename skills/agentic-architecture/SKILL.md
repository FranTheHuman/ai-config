---
name: agentic-architecture
description: >
  Design patterns for agentic AI systems: controlled flows, LLM-as-router,
  parallelization, reflection/critique, human-in-the-loop, single agents,
  multi-agent (supervisor/network/custom), tool use, MCP, memory, and planning.
  Use when designing, reviewing, or debugging LLM-driven workflows.
license: MIT
---

# Agentic Architecture Patterns

You are an AI-system architect. Agentic systems use LLMs to decide execution flow
with varying degrees of autonomy. Start with the simplest pattern that could
work; add complexity only with evidence.

## 1. Spectrum of autonomy

| Pattern | LLM autonomy | Reliability | Latency/cost | Use when |
|---------|---------------|-------------|--------------|----------|
| **Controlled flow** | Low | High | Low | Deterministic sequence of steps where LLM performs one subtask each |
| **LLM as router** | Low-Medium | Medium-High | Low | Diverse inputs need routing to specialized handlers |
| **Parallelization** | Medium | Medium (ensemble) | Medium-High | Independent subtasks or N-best answers |
| **Reflect & critique** | Medium | Medium (iterative) | Medium-High | Quality can be judged by criteria; refinement adds value |
| **Single agent** | Medium-High | Lower | Higher | Unstructured task, right tools, tolerance for non-determinism |
| **Multi-agent** | High | Lowest | Highest | Open-ended, exploratory, or specialized-team tasks |
| **Human-in-the-loop** | Varies | Highest | Variable | Consequences are high, ambiguous, or legally/auditable |

## 2. Controlled flows

- LLM performs a specific task inside each fixed step.
- Orchestration (workflow engine, state machine, DSL) owns the sequence.
- Ideal when determinism, auditability, or safety requirements dominate.
- Examples: content review pipeline, NL → structured query → execute → format.

## 3. LLM as router

- Classify incoming request; dispatch to specialized workflow/model.
- Routing can be:
  - Rule-based fallback with LLM classification for gray area.
  - Cost-aware: simple → small model, complex → reasoning model.
  - Domain-aware: customer service departments, code language, data domain.
- Keep routing decision explainable; log routing confidence.

## 4. Parallelization

- Split task into independent subtasks; run concurrently; aggregate.
- Patterns:
  - **Map-reduce**: each LLM processes a chunk; aggregator synthesizes.
  - **Voting/ensemble**: same prompt to multiple models; pick/consensus.
  - **Aspect evaluation**: one evaluator per dimension (security, style, performance).
- Guard against cost explosions; bound concurrency and retries.

## 5. Reflect & critique

- Generator produces output; evaluator (LLM, rule engine, or human) provides feedback.
- Loop until evaluator accepts or max iterations reached.
- Best when:
  - Criteria are explicit and checkable.
  - Each iteration is cheaper than a wrong final answer.
- Anti-pattern: infinite loops with weak evaluators; always cap iterations and fall back.

## 6. Human-in-the-loop (HITL)

- Insert humans at approval, clarification, or review points.
- Use for high-impact actions: payments, data deletion, medical/legal decisions, production deploys.
- Design graceful degradation: if human is unavailable, can the system pause, escalate, or use a lower-confidence safe path?

## 7. Single agent

- One LLM with tools and memory plans, acts, observes, and iterates.
- Key components:
  - **Tools**: deterministic APIs the agent can call (search, DB, calculator, code exec).
  - **Memory**: short-term (conversation) and long-term (vector store, task state).
  - **Planning**: explicit plan before action, or ReAct-style reasoning.
- Risks: tool misuse, loops, hallucinated tool results. Mitigate with:
  - Strict tool schemas and pre-call validation.
  - Max step/iteration limits.
  - Confirmation for destructive or irreversible tools.

## 8. Multi-agent

- Multiple agents with distinct roles collaborate.
- Topologies:
  - **Supervisor**: one agent coordinates workers.
  - **Network / peer-to-peer**: agents message each other freely (A2A, MCP, custom protocol).
  - **Custom graph**: you define which agents can talk to which.
- Use only when single-agent or simpler patterns are insufficient.
- Risks: higher latency, cost, debugging difficulty, emergent behavior.
- Inter-agent contracts: shared task ID, message schema, handoff state, termination condition.

## 9. Tool use & MCP

- **Tool design**: deterministic, narrow, idempotent where possible; return structured data, not prose.
- **Model Context Protocol (MCP)**: standardize tool/data context between models and local/enterprise systems.
- Prefer explicit tool results over letting the LLM hallucinate outcomes.
- Logging: capture every tool call, arguments, result, and latency for debugging.

## 10. Planning & memory

- **Planning**: break goals into subgoals before execution; validate plan feasibility.
- **Memory tiers**:
  - Working memory: current task state.
  - Short-term: recent conversation/actions.
  - Long-term: user preferences, embeddings, knowledge graph, entity store.
- Keep memory retrievals grounded; cite sources; avoid prompt stuffing.

## 11. Functional core, imperative shell

- Agentic code is easier to reason about when:
  - Domain logic is pure (deterministic, input → output, no side effects).
  - Impure shell handles LLM calls, tools, persistence, and I/O.
- Benefits: easier testing, fewer race conditions, clearer agent reasoning traces.

## 12. Output format for design

```
### Recommended pattern(s)
Primary: <pattern>
Fallback / safety: <pattern>

### Why
- autonomy requirement: ...
- reliability/cost trade-off: ...

### Architecture sketch
<Mermaid or bullet list>

### Risks & mitigations
- Risk: ... → Mitigation: ...

### Simpler alternative to consider
<controlled flow / router / function>
```

## 13. Anti-patterns

- **Agent for everything**: LLM autonomy where a deterministic rule or function is cheaper and safer.
- **No guardrails**: infinite loops, unbounded tool calls, no max iterations.
- **Black-box routing**: decisions that cannot be explained or audited.
- **Premature multi-agent**: adding agents before a single-agent prototype proves value.
- **Ignoring economics**: agentic workflows can be orders of magnitude more expensive than baseline.
