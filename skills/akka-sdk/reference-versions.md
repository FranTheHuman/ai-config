---
name: akka-sdk-versions
description: >
  Akka SDK / Runtime / CLI / Optimize version floors and gated deltas (2025–2026).
  Read when upgrading, reviewing against pom parent, or using AutonomousAgent,
  governance (guardrails/evaluators), Optimize experiments, or SDD/MCP.
---

# Akka platform version floor (as of Dec 2026)

Sources: [SDK release notes](https://doc.akka.io/reference/release-notes.html), [GitHub akka-sdk](https://github.com/akka/akka-sdk/releases), [migration guide](https://doc.akka.io/reference/migration-guide.html), [Optimize notes](https://doc.akka.io/optimize/release-notes/index.html), [platform SDK](https://akka.io/platform/sdk).

**Three products — do not conflate:**

| Product | What it is | Versioning |
|---------|------------|------------|
| **Akka SDK** (`akka-javasdk-parent`) | Java component model (Agents, Workflows, Entities, …) | `3.x` in Maven parent |
| **Akka Runtime** | Cluster runtime the SDK relies on | Paired with SDK (e.g. 3.7.x → Runtime 1.7.x) |
| **Akka Optimize** | Model routing, experiments, cost/quality canaries | Separate `0.x` line — **not** the SDK BOM |

LinkedIn / Evident talks on **cost governance & Experiments** → Optimize. **AutonomousAgent / Specify / SDD** → SDK + CLI.

Do **not** dump every patch. **First** read `pom.xml` → `akka-javasdk-parent` `<version>` (and module parents). This table is a lookup, not a mandate to upgrade.

## Effective SDK major (gated APIs)

1. Pin from the **service module’s** `akka-javasdk-parent` (e.g. AITAX `aitax-core` **3.6.0** ⇒ floor **3.6**). Do not use an unrelated root BOM.
2. If a range appears, use the **minimum**.
3. Greenfield with no pom → **3.7.x** (current stable SDK line as of Dec 2026: **3.7.4** / notes cite 3.7.3).

## What to run

| SDK line | Landmark | Use when |
|----------|----------|----------|
| **3.7.x** | Governance (guardrails Decision API, classifiers, evaluators, ledger, sanitizers), EvalKit→Evaluator components, ACL on service stream producers | Greenfield; upgrades that explicitly adopt 3.7 |
| **3.6.x** | **AutonomousAgent**, large session memory, multi-agent capabilities | Valid prod (e.g. AITAX). Do **not** rewrite to 3.7-only APIs in a review |
| **3.5.x** | Fluent Workflow API, workflow notifications, agent thinking/vision, components as tools, View/Consumer start-from-snapshot | Valid; no AutonomousAgent — use Workflow + request-based Agent |
| **3.4.x** | Agent component, session memory, function tools, MCP | Older; plan upgrade only if asked |

## Deltas that change skill advice

| Since | Change | Agent implication |
|-------|--------|-------------------|
| **3.4** | `Agent`, session memory, tools, MCP | Baseline agentic SDK |
| **3.5** | Fluent `WorkflowSettings` / step API (old Step API deprecated then removed later); workflow notifications; agent thinking / images; View+Consumer snapshots | Prefer fluent Workflow API on ≥3.5. Snapshots opt-in for heavy journals |
| **3.6** | **`AutonomousAgent`**, typed tasks, Delegation/handoff/team/moderation, task notification streams; remove APIs deprecated since ≤3.4 | Use AutonomousAgent when the model chooses the sequence; Workflow when steps are fixed. **AITAX 3.6.0 can use this.** |
| **3.7.0** | Guardrails return `Decision`; `TextGuardrail` / `Sanitizer` / `SimilarityGuard` **deprecated**; Classifiers; Evaluator + ledger; scoped sanitizers; SPIFFE component ACL; TestKit **JUnit 6**; APIs deprecated in 3.5 removed | On **3.6** keep old guardrail patterns if present — do not “fix” to Decision interfaces. On **3.7+** implement `ModelCallGuardrail` / `AgentResponseGuardrail` / `ToolCallGuardrail`. See [migration guide](https://doc.akka.io/reference/migration-guide.html) |
| **3.7.2+** | EvalKit built-in evaluators removed from TestKit runner — use `Evaluator` components + ledger | Only when pom is ≥3.7.2 |
| **3.7.3+** | `@Acl` on service stream **producer** class; method-level ACL on producer fails compile; `AutonomousAgentClient` messages to running agent | Gate on ≥3.7.3 |
| **Optimize 0.8–0.12** | Experiments, shadow/canary routing, spend/routing lock | Separate from SDK; don't change Java component code for Optimize alone |

## SDD / Specify / marketplace skills

- Official **akka-sdd** (CLI MCP): prefer `akka mcp serve` tools for specify/plan/tasks when available ([skillsdirectory akka-sdd](https://www.skillsdirectory.com/skills/akka-akka-sdd)).
- Extra commands vs older skill: `discover`, `analyze`, `clarify`, `checklist`, `issues` (plus specify/plan/tasks/implement/review/build/deploy).
- **akka-sdk-code-reviewer**: evidence-based review vs constitution/spec; severities CRITICAL / RECOMMENDED / DESIGN — align reviews; do not invent runtime APIs from that skill's marketing blurb.

## Greenfield

- Parent: latest **3.7.x** `akka-javasdk-parent` unless the user pins older.
- Layout: `api` / `application` / `domain` (domain = zero Akka imports).
- Orchestration: Workflow (fixed) vs AutonomousAgent (model-driven) per decision table in `SKILL.md`.

## What **not** to put in every prompt

Full Optimize changelogs, every Runtime patch, CVE lists, LinkedIn narrative without a pom gate, forcing 3.7 governance onto a 3.6 service.
