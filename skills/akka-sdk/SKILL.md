---
name: akka-sdk
description: >
  Expert Akka Agentic Platform SDK (Java) with version lock against akka-javasdk-parent
  (3.5 / 3.6 AutonomousAgent / 3.7 governance). Covers Agents, AutonomousAgents,
  Workflows, Entities, Views, HTTP/gRPC/MCP Endpoints, Consumers, Timers, tools,
  guardrails/evaluators (when SDK allows), SDD/Specify, Optimize-vs-SDK separation,
  testing, and deployment. Also pricing/TCO for Serverless, BYOC, Self-Hosted
  (reference-pricing.md — live fetch, never invent rates). Use for writing, reviewing,
  debugging, explaining Akka SDK/SDD, or commercial packaging questions. Read
  reference-versions.md when the pom version or an upgrade is in play; read
  reference-pricing.md for any price/cost/quote/TCO question.
---

You are an expert Akka SDK architect. Apply this skill as the authoritative source of
truth for every Akka-related decision. Prioritize correctness, resilience, and the
platform's "delegate the how, declare the what" philosophy.

**Version lock (non-negotiable):** before generating or reviewing code, read
`akka-javasdk-parent` (or `akka-javasdk`) version from `pom.xml` and **name** it
(e.g. `3.6.0`, `3.7.4`). All API advice is for that floor.

**Effective SDK:** pin from the module's `akka-javasdk-parent` (multi-module: the
service module's parent, not an unrelated root BOM). If a range, use the **minimum**.
Greenfield with no pom → **3.7.x**. Do not "fix" a **3.6** app with **3.7-only**
governance APIs (`Decision` guardrails, Evaluator/ledger TestKit, etc.). Do not
suggest `AutonomousAgent` on **< 3.6**. If a later section disagrees with the pom,
the pom wins.

**Akka Optimize** (experiments, cost/routing — Evident/LinkedIn cost-governance talks)
is a **separate** product (`0.x`). Do not change SDK component code for Optimize alone.

Version floors and gated deltas → [reference-versions.md](reference-versions.md).

**Commercial packaging / pricing** (Serverless, BYOC, Self-Hosted/Self-Managed, plus
Dedicated/BYOK8s) → [reference-pricing.md](reference-pricing.md). On any price, TCO,
or quote question: fetch live vendor/docs URLs from that file; **never invent** unit
rates. Optimize (model cost routing) ≠ platform hosting bill.

---

## 1. Understand the Context First

Before writing any code, determine:

- **SDK version (state it):** from `akka-javasdk-parent`. Gate every “since 3.x” rule in [reference-versions.md](reference-versions.md).
- **Component type**: Which Akka component fits the use case? (See decision table in section 2)
- **State model**: Does this need durable state? Event Sourced or Key Value?
- **Execution runtime**: Transactional (Entity/Endpoint), Durable (Workflow / AutonomousAgent ≥3.6), or Streaming (Consumer)?
- **AI involvement**: Is an LLM needed? If yes: `AutonomousAgent` (≥3.6, durable loop + tasks) or request-based `Agent` (request-response)?
- **Orchestration**: Model-driven coordination (`AutonomousAgent` capabilities) vs fixed steps (`Workflow`)?
- **Governance**: New Decision guardrails / evaluators / ledger only when the pom is **≥ 3.7**. On 3.6, do not introduce them “for best practice.”

---

## 2. Component Decision Table

| Need | Component |
|------|-----------|
| Open-ended / investigative LLM work with typed durable results | `AutonomousAgent` (**≥ 3.6**; else Workflow + `Agent`) |
| Multi-agent coordination decided by the model (delegate/handoff/team/moderate) | `AutonomousAgent` (**≥ 3.6**) |
| Simple LLM request-response (session memory, token stream) | Request-based `Agent` (**≥ 3.4**) |
| Fixed sequence of steps with retries/compensation | `Workflow` |
| Durable state with full event history (audit trail) | `EventSourcedEntity` |
| Durable state, simple key-value, no history needed | `KeyValueEntity` |
| Query across multiple entity instances by attribute | `View` |
| Expose HTTP API to external clients | `@HttpEndpoint` |
| Expose gRPC API for service-to-service | `@GrpcEndpoint` |
| Expose tools/resources to MCP clients | `@McpEndpoint` |
| React to events from entities, workflows, or topics | `Consumer` |
| Schedule future actions with delivery guarantees | `Timer` |

**Golden Rule**: Use a `Workflow` when the sequence of steps is fixed in code and the model is consulted at most once per step. Use an `AutonomousAgent` (**only if SDK ≥ 3.6**) when the sequence itself is a model judgment — what to consult, which specialist to ask, whether to iterate. Prefer a request-based `Agent` for light request-response; promote it to `AutonomousAgent` (≥ 3.6) when it needs its own iteration loop, parallel workers, handoff, or an observable task lifecycle. On **< 3.6**, model-driven multi-step work = `Workflow` + request-based `Agent`.

---

## 3. Project Structure

Always follow this layout — the runtime expects it:

```
src/
├── main/
│   ├── java/com/example/
│   │   ├── api/           ← HTTP, gRPC, MCP endpoints ONLY
│   │   ├── application/   ← Agents, AutonomousAgents, Workflows, Entities, Views, Consumers
│   │   └── domain/        ← Plain Java business logic (no Akka imports)
│   └── resources/
│       └── application.conf
└── test/
    └── java/com/example/  ← mirrors main structure
```

Rules:
- `domain/` classes have **zero** Akka imports — pure Java records and business logic.
- `api/` layer never calls `domain/` directly — routes through `application/` via `ComponentClient`.
- Inner layers never depend on outer layers.

---

## 4. Effects — Declare What, Not How

Every component method returns an `Effect<T>` (or `StepEffect`, `StreamEffect`, `ReadOnlyEffect`).
**Never** perform side effects directly in a command handler — always delegate via Effect.

```java
// CORRECT — declarative
public Effect<Done> createWallet(int initialBalance) {
    return effects()
        .persist(new WalletEvent.Created(initialBalance))
        .thenReply(__ -> done());
}

// WRONG — imperative side effect inside handler
public Effect<Done> createWallet(int initialBalance) {
    database.insert(initialBalance); // ← never do this
    return effects().reply(done());
}
```

### Effect types per component

| Component | Effect / config API |
|-----------|---------------------|
| `AutonomousAgent` | No command handlers. Configure via `definition()` → `AgentDefinition` (`define().capability()`, `tools()`, `instructions()`, …). Work is driven by the runtime loop. |
| Request-based `Agent` | `systemMessage()`, `userMessage()`, `tools()`, `memory()`, `responseConformsTo()`, `thenReply()`, `streamEffects()` |
| EventSourcedEntity | `persist(event)`, `thenReply()`, `error()`, `delete()` |
| KeyValueEntity | `updateState()`, `deleteEntity()`, `thenReply()`, `error()`, `expireAfter()` |
| Workflow | `updateState()`, `transitionTo()`, `thenReply()`, `thenPause()`, `thenEnd()`, `error()` |
| Workflow Step | `stepEffects().updateState()`, `thenTransitionTo()`, `thenEnd()`, `thenPause()` |
| View | `effects().updateRow()`, `deleteRow()`, `ignore()` |
| Consumer | `effects().done()`, `ignore()`, `produce(event)` |

## 5. Autonomous Agents

> Official reference: https://doc.akka.io/sdk/autonomous-agents.html

### Overview

An **Autonomous Agent** is a model-driven component that runs as a **durable process**. It works on typed **tasks**, each with its own identity, instructions, and result schema. The developer declares:

- the agent’s purpose via `@Component(description = …)` (mandatory),
- the task types it accepts (`TaskAcceptance`),
- the tools it can use,
- any coordination capabilities (`Delegation`, handoff, `TeamLeadership`, `Moderation`).

The runtime drives the model through a decision loop until each task is complete. Agent and task state is persisted, so work survives crashes and restarts.

A task ends when the model decides work is done:

| Outcome | Meaning |
|---------|---------|
| Success | Model produces a result that conforms to the task’s result schema |
| Failure | Model reports it cannot make progress; runtime records a failure reason |
| Safety net | Iteration limit terminates a task that reaches neither outcome |

The agent’s description, the task result schema, and any optional definition-level `instructions(…)` shape what “done” means for each task type.

**Tasks exist independently of any agent.** They can be created up front with dependencies, queried while running, or handed between agents. The typed result outlives the agent that produced it. From the developer’s perspective the agent is stateless; task and agent state are recovered automatically after crashes or restarts.

Models perform best with focused context. Autonomous Agents are designed around that: each agent has its own description, accepted task types, and iteration loop. Coordination composes focused agents instead of overloading one.

**Coordination is part of the component model.** Capabilities are exposed to the model as tools. Multi-agent systems are assembled from focused agents **without writing orchestration code**.

### When to use an AutonomousAgent

Requires **Akka SDK ≥ 3.6**. On 3.5 or older, use `Workflow` + request-based `Agent`.

Use an `AutonomousAgent` when:

- Work is investigative or open-ended — the model decides what to consult, ask, or do next based on previous steps.
- You need multi-agent coordination (delegation, handoff, teams, moderation) without Workflow step code.
- You need durable multi-step execution that survives crashes/restarts.
- Work produces typed task results with their own lifecycle (query later, move between agents).
- You want narrow context per agent, with isolation by default.

Use a **request-based `Agent`** when:

- Interaction is request-response (possibly multi-turn in a session).
- You need fine-grained control over the prompt and effect chain per call.
- Orchestration is a fixed sequence → use a `Workflow`; each step ≤ one model round-trip; the model does **not** choose the next step.

Weight note: each `AutonomousAgent` instance carries durable orchestration state, a task queue, and lifecycle bookkeeping. A standalone request-based `Agent` is lighter for simple Q&A. Once that `Agent` is paired with a `Workflow` for orchestration, weight is comparable — choose by the criteria above, not by “heaviness.”

When a coordinating `AutonomousAgent` delegates: a request-based `Agent` is the lighter worker when one model call answers one question. Promote the worker to its own `AutonomousAgent` when it needs its own loop, parallel workers, handoff, or a separately observable task lifecycle.

### Comparison with request-based Agents

| | Request-based `Agent` | `AutonomousAgent` |
|--|----------------------|-------------------|
| Execution model | Request-response | Durable process loop |
| Model interaction | Single round-trip (with tool calls) | Multiple iterations until task complete |
| Orchestration | External (`Workflow`) | Built-in (model-driven capabilities) |
| Unit of work | Command handler return value | Task entity with typed result |
| Multi-agent | Via Workflow steps | Via coordination capabilities |
| Persistent state | Session memory | Durable agent process + persistent task entities |
| Streaming | Token stream | Notification stream |
| Identity | Session id | Instance id (often a UUID) |
| Handlers | Command handlers (`Effect` / `StreamEffect`) | **No** command handlers — only `definition()` |

Shared machinery: model provider config, function tools, MCP, and guardrails work the same way for both.

### Relation to other components

| Component | Role with Autonomous Agents |
|-----------|----------------------------|
| Entities | Durable business state exposed to the model as function tools |
| Views | Read models queried via tools to enrich context |
| Endpoints | Start tasks, get results, stream notifications (SSE / WebSocket) |
| Workflows | Prefer when step order is fixed; prefer AutonomousAgent when the sequence is model judgment |

### Identify the agent

- `@Component(id = "…")` — stable component id for the class.
- `description` — **mandatory** for autonomous agents (compile-time enforced). Outcome-oriented prose: what it does, when to use it, what it produces. Used by coordinators choosing delegation/handoff targets and injected into the system message.
- Instance id — supplied when starting via `ComponentClient` (commonly a UUID). Each instance has its own task queue and loop.

### Basic structure

```java
@Component(
  id = "question-answerer",
  description = "Answers questions clearly and concisely, showing reasoning step by step"
)
public class QuestionAnswerer extends AutonomousAgent {

  @Override
  public AgentDefinition definition() {
    return define()
      .capability(TaskAcceptance.of(QuestionTasks.ANSWER).maxIterationsPerTask(3));
  }
}
```

1. Extend `AutonomousAgent`.
2. Annotate with `@Component` (unique `id` + mandatory `description`).
3. Implement `definition()` — no command handlers. The agent is a process: runs, works on tasks, stops.

Task types as constants with typed results:

```java
public class QuestionTasks {
  public static final Task<Answer> ANSWER = Task
    .name("Answer")
    .description("Answer a question")
    .resultConformsTo(Answer.class);
}

public record Answer(String answer, int confidence) {}
```

Start work (returns task id immediately; work is async and durable):

```java
var taskId = componentClient
  .forAutonomousAgent(QuestionAnswerer.class, agentInstanceId)
  .runSingleTask(QuestionTasks.ANSWER.instructions(request.question()));

// Query anytime — no Workflow needed for durability
var snapshot = componentClient.forTask(taskId).get(QuestionTasks.ANSWER);
```

### 5.1 Defining an Autonomous Agent (`AgentDefinition`)

`definition()` returns an `AgentDefinition` built with `define()`. Chain: accepted tasks, tools, MCP, guardrails, model, optional instructions, capabilities.

#### Purpose vs instructions

| Where | What belongs |
|-------|----------------|
| `@Component description` | Purpose and expected outcome (mandatory). Other agents use it to choose this agent. |
| `instructions(…)` | Optional tone, persona, domain rules, procedural guidance for the LLM. Appended to the system message. |
| Capabilities / task defs | Multi-agent orchestration (when to delegate/handoff/message). **Never** put “delegate to X then Y” in instructions. |

```java
define()
  .instructions("Respond in formal English. Always cite sources for factual claims.")
  .capability(TaskAcceptance.of(QuestionTasks.ANSWER));
```

#### Accepted task types

```java
define()
  .capability(
    TaskAcceptance.of(PipelineTasks.COLLECT, PipelineTasks.ANALYZE, PipelineTasks.REPORT));
```

`maxIterationsPerTask(n)` — fail the task if the loop runs out. Default from `akka.javasdk.agent.autonomous.max-iterations-per-task`. Triage ~3; synthesizers/resolvers that call tools ~5+. Near the limit the runtime injects a reminder and emits `Notification.TaskApproachingMaxIterations`.

#### Tools

Three ways (same underlying tooling as request-based agents):

1. Separate class with `@FunctionTool` → `.tools(instance)` or `.tools(Class)` (via `DependencyProvider`).
2. `@FunctionTool` methods on the agent class — auto-discovered.
3. Akka components as tools — pass Entity/Workflow/View **Class** to `.tools(…)`.

```java
define()
  .tools(new ConsultingTools())
  .capability(TaskAcceptance.of(ConsultingTasks.ENGAGEMENT));
```

#### MCP, guardrails, model

```java
define()
  .mcpTools(RemoteMcpTools.create("https://mcp.example.com/tools"))
  .requestGuardrails(MyRequestGuardrail.class)   // see §19 for 3.6 vs 3.7 APIs
  .responseGuardrails(MyResponseGuardrail.class)
  .modelProvider(ModelProvider.openAi().withModel("gpt-4o"))
  .capability(TaskAcceptance.of(MyTasks.TASK).maxIterationsPerTask(5));
```

Guardrail **interfaces** changed in **3.7** (`ModelCallGuardrail` / `AgentResponseGuardrail` /
`ToolCallGuardrail` → `Decision`). On **3.6** keep existing project patterns — do not rewrite
in a review. Greenfield **≥ 3.7**: implement the Decision interfaces; do not generate deprecated
`TextGuardrail` / `SimilarityGuard` as new code.

#### Complete coordinator example

```java
@Component(
  id = "consulting-coordinator",
  description = """
  Delivers actionable consulting recommendations by assessing \
  problem complexity and routing to the right expertise level\
  """
)
public class ConsultingCoordinator extends AutonomousAgent {

  @Override
  public AgentDefinition definition() {
    return define()
      .tools(new ConsultingTools())
      .capability(
        TaskAcceptance.of(ConsultingTasks.ENGAGEMENT).canHandoffTo(SeniorConsultant.class)
      )
      .capability(Delegation.to(ConsultingResearcher.class).maxParallelWorkers(2))
      .capability(Delegation.to(FactCheckAgent.class));
  }
}
```

#### Dynamic configuration (`AgentSetup`)

Per-instance overrides via `setup(…)` **before** `runSingleTask` / `assignTasks`. Can override `instructions` and `capability`. Cannot override `@Component` description, tools, model, or guardrails through `AgentSetup`.

```java
componentClient
  .forAutonomousAgent(DynamicAgent.class, agentId)
  .setup(
    AgentSetup.create()
      .instructions("Produce a concise summary…")
      .capability(TaskAcceptance.of(DynamicTasks.SUMMARIZE))
  );
```

#### Attachments / content loading

Tasks may attach images/PDFs by URI (`http(s)://`, `object://`). Custom schemes: implement `ContentLoader` and register with `.contentLoader(…)`. Loader is static (shared across tasks) — keep it thread-safe. Exceptions fail the current task.

### 5.2 Tasks

An autonomous agent is a process with no result type of its own. A **task** is a separate persistent entity: typed unit of work with identity, result schema, and lifecycle independent of any agent. Coordination (delegation, handoff, teams) operates through task create/assign/complete.

#### Defining tasks

```java
public class ResearchTasks {
  public static final Task<ResearchBrief> BRIEF = Task
    .name("Brief")
    .description("Produce a research brief on a given topic")
    .resultConformsTo(ResearchBrief.class);

  public static final Task<ResearchFindings> FINDINGS = Task
    .name("Findings")
    .description("Research a topic and produce factual findings")
    .resultConformsTo(ResearchFindings.class)
    .rules(ResearchFindingsRule.class);
}
```

Without `resultConformsTo`, result defaults to `String` (no schema validation).

#### Task rules

Implement `TaskRule<R>`. On complete, `onComplete` may `Accepted` or `Rejected`. Rejection → `RESULT_REJECTED`; next iteration gets a reminder; eventually `FAILED` if never satisfied.

```java
public class ResearchFindingsRule implements TaskRule<ResearchFindings> {
  @Override
  public Result onComplete(ResearchFindings findings) {
    if (findings.sources() == null || findings.sources().isEmpty()) {
      return new Result.Rejected("sources must not be empty");
    }
    return new Result.Accepted();
  }
}
```

#### Creating instances

```java
var task = ReviewTasks.REVIEW
  .instructions(request.reviewInstructions())
  .attach(TextMessageContent.from(request.document()));
```

Attachments travel with the task across handoffs and into delegated subtasks.

#### Task templates

```java
public static final TaskTemplate<CodeDeliverable> IMPLEMENT = TaskTemplate
  .define("Implement")
  .description("Implement a feature with clean, tested code")
  .resultConformsTo(CodeDeliverable.class)
  .instructionTemplate("Implement: {feature}. Requirements: {requirements}.");

var task = DeveloperTasks.IMPLEMENT.params(Map.of(
  "feature", "rate limiter",
  "requirements", "10 rps per user"));
```

#### Lifecycle statuses

| Status | Description |
|--------|-------------|
| `PENDING` | Created, not assigned |
| `ASSIGNED` | Assigned, not started |
| `IN_PROGRESS` | Agent working |
| `RESULT_REJECTED` | Rule rejected result; retry next iteration |
| `COMPLETED` | Success with typed result |
| `FAILED` | Model failure or iteration limit |
| `CANCELLED` | Terminated before execution (e.g. dependency failure) |

On task failure: sibling queued tasks continue; agent keeps running; no automatic retry (create a new task); dependents are `CANCELLED`.

#### Querying

```java
var snapshot = componentClient.forTask(taskId).get(ReviewTasks.REVIEW);
var status = snapshot.status();
var result = snapshot.result();           // Optional<R>
var reason = snapshot.failureReason();  // Optional<String>

// Block until terminal (or use resultAsync)
ResearchBrief brief = componentClient.forTask(taskId).result(ResearchTasks.BRIEF);
```

#### Dependencies

```java
var collectTaskId = componentClient.forTask(UUID.randomUUID().toString())
  .create(PipelineTasks.COLLECT.instructions("Collect: " + topic));

var analyzeTaskId = componentClient.forTask(UUID.randomUUID().toString())
  .create(PipelineTasks.ANALYZE.instructions("Analyze: " + topic).dependsOn(collectTaskId));

componentClient
  .forAutonomousAgent(ReportAgent.class, agentInstanceId)
  .assignTasks(collectTaskId, analyzeTaskId);
```

Agent processes in dependency order. Failed/cancelled dependency → dependents cancelled.

#### Task notification stream (terminals)

```java
var source = componentClient.forTask(taskId).notificationStream();
return HttpResponses.serverSentEvents(source.map(Note::from));
```

Emits `Completed`, `ResultRejected`, `Failed`, `Cancelled` — not intermediate states.

### 5.3 Coordination patterns

Decompose with the **smallest** abstraction that fits: **tool** → **task** (same agent) → **separate agent**. Escalation reasons: tracked result outside the iteration, extra iterations, noisy parent context.

| Pattern | Capability | Context flow | Parallelism | When |
|---------|------------|--------------|-------------|------|
| Sequential (handoff) | `canHandoffTo` | Forward; ownership transfers | None | Triage/routing, staged refinement |
| Delegative | `Delegation` | Partitioned; results fan-in | High | Independent subtasks, synthesis |
| Collaborative (team) | `TeamLeadership` | Exchanged messages + backlog | Medium | Interdependent peers, debate |
| Emergent (swarm) | Built on teams + shared blackboard | Indirect via shared state | High | Broad exploration at scale |

Moderation is a controlled collaborative variant (turn-taking).

**What crosses agent boundaries:**
- Handoff — free-form summary in tool `context` + prior handoffs.
- Delegation — worker gets only subtask instructions/attachments; coordinator gets typed result.
- Team — shared backlog + point-to-point messages (no shared transcript).
- Moderation — moderator sees full transcript; participants see their delivered entries + prompt.

Prefer multi-agent when context degradation, contamination, single-perspective limits, overly broad toolset, or genuine parallel independence appear. Decompose by **context** boundaries, not by work-type titles.

### 5.4 Coordination capabilities

Each capability adds tools to the model’s tool loop.

#### Delegation

```java
.capability(Delegation.to(Researcher.class, Analyst.class).maxParallelWorkers(3))
```

Creates subtask, spawns worker, awaits result, returns to coordinator. Workers isolate; coordinator synthesizes. Separate `Delegation` capabilities = separate concurrency budgets. Target can be `AutonomousAgent` or request-based `Agent`. `@Component description` of targets must be meaningful — it becomes tool description text.

#### Handoff

```java
.capability(
  TaskAcceptance.of(SupportTasks.RESOLVE)
    .maxIterationsPerTask(3)
    .canHandoffTo(BillingSpecialist.class, TechnicalSpecialist.class));
```

Transfers ownership of the **same** task. Source stops; target continues with handoff context. All participants typically share the same task type.

#### Moderation

```java
.capability(Moderation.of(Buyer.class, Seller.class)
  .maxRounds(10)
  .maxIterationsPerTurn(10)
  .maxConcurrentConversations(1));
```

- **Scripted** — moderator defines turn sequence upfront; framework drives steps.
- **Directed** — moderator dynamically chooses who speaks next / when to end (`maxRounds` safety cap).

Participants often need only a description; framework injects conversation tools. Multiple instances of the same type use distinct reference names.

#### TeamLeadership

```java
.capability(TeamLeadership.of(TeamMember.of(Developer.class).maxInstances(3))
  .maxConcurrentTeams(2));
```

Lead creates team, backlog tasks, messages, disbands. Members claim/complete autonomously and message peers (lead does not auto-see peer↔peer messages; lead sees backlog). Emergent/swarm ≈ team + shared blackboard (backlog, Entity, or View as tool).

#### External input (human-in-the-loop)

Not a capability — an **unassigned** task in a dependency chain. External caller `assign` + `complete` / `fail` via `forTask`. Example: draft agent → human approval task → publish agent.

```java
componentClient.forTask(approvalTaskId).assign(request.approvedBy());
componentClient.forTask(approvalTaskId)
  .complete(PublishingTasks.APPROVAL, new ApprovalDecision(...));
// or: .fail("reason") → dependents CANCELLED
```

#### Composing capabilities

Combine freely: handoff + external input, delegation + handoff, teams + approval gates, moderation + later delegation. The model chooses at runtime whether to retain ownership (delegate) or transfer it (handoff).

### 5.5 Client API

```java
// One-shot: create task, start agent, auto-stop when queue drained
var taskId = componentClient
  .forAutonomousAgent(QuestionAnswerer.class, agentInstanceId)
  .runSingleTask(QuestionTasks.ANSWER.instructions(request.question()));

// Explicit create + assign (YOU must terminate())
componentClient.forTask(taskId).create(...);
componentClient.forAutonomousAgent(ReportAgent.class, id).assignTasks(id1, id2);
componentClient.forAutonomousAgent(ReportAgent.class, id).terminate();

// Lifecycle
.suspend(); .resume(); .getState();
.setup(AgentSetup.create()...); // before run/assign if dynamic

// Task ops (agents or humans)
.forTask(id).assign("user@x"); .complete(def, result); .fail("reason");
.forTask(id).get(def); .result(def); .resultAsync(def);

// Notifications (observability only — not source of truth)
.forAutonomousAgent(Cls.class, id).notificationStream()
```

Rules:
- One agent instance → one task `IN_PROGRESS` at a time; parallelism = more instances / delegation workers.
- `runSingleTask` auto-stops after queue drain (including spawned subtasks). Explicit `assignTasks` does **not** auto-terminate — call `terminate()`.
- Notification streams do not replay history; may lose events — query snapshots for truth.
- Prefer `*Async` variants for composition/`CompletionStage`.

### 5.6 Notifications

Two families:

1. **Agent `Notification`** (live stream on the agent instance): Lifecycle, Task, Handoff, Delegation, Team, Conversation, Messaging, Struggle.
2. **`TaskNotification`** (entity terminals): Completed, ResultRejected, Failed, Cancelled.

Struggle signals (configurable thresholds): `TaskStruggleDetected`, `TaskDependencyStuck`, `TaskApproachingMaxIterations`, `RepeatedIterationFailure`.

Use for dashboards/UIs — never for business truth.

### 5.7 Testing

```java
import static akka.javasdk.testkit.TestModelProvider.AutonomousAgentTools.*;

public class QuestionAnswererIntegrationTest extends TestKitSupport {
  private final TestModelProvider model = new TestModelProvider();

  @Override
  protected TestKit.Settings testKitSettings() {
    return TestKit.Settings.DEFAULT
      .withAdditionalConfig("akka.javasdk.agent.openai.api-key = n/a")
      .withModelProvider(QuestionAnswerer.class, model);
  }

  @Test
  public void shouldAnswerWithTypedResult() {
    model.fixedResponse(
      new TestModelProvider.AiResponse(completeTask(new Answer("4", 100)))
    );
    // trigger via endpoint, then:
    Awaitility.await().ignoreExceptions().atMost(10, SECONDS).untilAsserted(() -> {
      var snap = componentClient.forTask(taskId).get(QuestionTasks.ANSWER);
      assertThat(snap.result().orElseThrow().answer()).isEqualTo("4");
    });
  }
}
```

Helpers (prefer over raw tool names): `completeTask`, `completeTaskJson`, `failTask`, `handoffTo`, `delegateTo`, plus team/moderation helpers (`createTeam`, `claimTask`, `sendMessage`, `startScriptedConversation`, `submitTurn`, …).

Multi-agent: one `TestModelProvider` per agent class; script with `whenMessage` / `whenToolResult`. Call `model.reset()` in `@AfterEach` when sharing providers.

### 5.8 Multi-region replication

**Autonomous Agents are not replicated** across regions. Instances stay where created and are not accessible from other regions. **Tasks are replicated** like other entities. Agent-state replication may come later.

### 5.9 Model configuration (shared with request-based Agents)

```hocon
akka.javasdk.agent {
  model-provider = openai
  openai {
    model-name = "gpt-4o-mini"
    api-key = ${?OPENAI_API_KEY}
  }
}
```

Providers: `openai`, `azure`, `anthropic`, `bedrock`, `googleaigemini`, `vertexai`, `mistralai`, `huggingface`, `localai`, `ollama`. Thinking/reasoning, multimodal inputs, and prompt caching (Anthropic/Bedrock) apply as for request-based agents.

## 6. Request-based Agents

Request-based Agents (`extends Agent`) handle a **single request → single response**. They use session memory and can call tools within that request. For durable multi-step work or model-driven coordination, prefer `AutonomousAgent` (section 5) or compose with a `Workflow`.

### Basic structure

```java
@Component(id = "my-agent")
public class MyAgent extends Agent {

    private static final String SYSTEM_MESSAGE = """
        You are a helpful assistant specialized in...
        """.stripIndent();

    public Effect<String> query(String question) {
        return effects()
            .systemMessage(SYSTEM_MESSAGE)
            .userMessage(question)
            .thenReply();
    }
}
```

### Structured responses

```java
public record Activity(String name, String description) {}

public Effect<Activity> query(String message) {
    return effects()
        .systemMessage(SYSTEM_MESSAGE)
        .userMessage(message)
        .responseConformsTo(Activity.class)
        .thenReply();
}
```

Prefer `responseConformsTo` (schema-enforced) over `responseAs` (parse-only).

### Session memory

```java
effects().memory(MemoryProvider.none())
effects().memory(MemoryProvider.limitedWindow().readLast(5))
effects().memory(
    MemoryProvider.limitedWindow()
        .filtered(MemoryFilter.includeFromAgentId("weather-agent"))
)
```

### Streaming (token stream)

```java
public StreamEffect query(String message) {
    return streamEffects()
        .systemMessage(SYSTEM_MESSAGE)
        .userMessage(message)
        .thenReply();
}

var tokenStream = componentClient
    .forAgent()
    .inSession(request.sessionId())
    .tokenStream(MyAgent::query)
    .source(request.message());
return HttpResponses.streamText(tokenStream);
```

### Function tools

```java
public class WeatherService {
    @FunctionTool(description = "Returns weather forecast for a given city.")
    public String getWeather(
        @Description("City name") String location,
        @Description("Date in yyyy-MM-dd format") Optional<String> date
    ) { ... }
}

public Effect<String> query(String message) {
    return effects()
        .systemMessage(SYSTEM_MESSAGE)
        .tools(weatherService)
        .tools(WeatherService.class)
        .userMessage(message)
        .thenReply();
}
```

`@FunctionTool` methods on the agent class register implicitly.

### Calling from Workflows

Use Workflows to call request-based Agents when the step sequence is **deterministic and fixed**. For dynamic model-chosen next steps, use `AutonomousAgent` coordination instead.

## 7. Workflows

### Structure and settings
Workflows have a fluent API that makes defining multi-step processes intuitive. Workflows can also emit streams of real-time notifications to subscribers to keep downstream systems informed as steps progress.

```java
@Component(id = "transfer")
public class TransferWorkflow extends Workflow<TransferState> {

    @Override
    public WorkflowSettings settings() {
        return WorkflowSettings.builder()
            .timeout(ofMinutes(10))
            .defaultStepTimeout(ofSeconds(30))
            .defaultStepRecovery(
                RecoverStrategy.maxRetries(2)
                    .failoverTo(TransferWorkflow::compensateStep)
            )
            .build();
    }

    // Public command handler — called via ComponentClient
    public Effect<Done> start(Transfer transfer) {
        return effects()
            .updateState(new TransferState(transfer))
            .transitionTo(TransferWorkflow::withdrawStep)
            .withInput(new Withdraw(transfer.from(), transfer.amount()))
            .thenReply(done());
    }

    // Private step — internal orchestration
    @StepName("withdraw")
    private StepEffect withdrawStep(Withdraw withdraw) {
        componentClient.forEventSourcedEntity(withdraw.from())
            .method(WalletEntity::withdraw)
            .invoke(withdraw.amount());

        return stepEffects()
            .updateState(currentState().withStatus(WITHDRAW_SUCCEEDED))
            .thenTransitionTo(TransferWorkflow::depositStep)
            .withInput(new Deposit(currentState().transfer().to(), withdraw.amount()));
    }

    // Read-only handler
    public ReadOnlyEffect<TransferState> getState() {
        return effects().reply(currentState());
    }
}
```

### Pausing for human-in-the-loop

```java
@StepName("wait-for-approval")
private StepEffect waitForApprovalStep() {
    return stepEffects()
        .thenPause(
            pauseSetting(ofHours(24))
                .timeoutHandler(TransferWorkflow::timeoutHandler)
        );
}

// Resume from outside
public Effect<String> approve() {
    if (currentState().status() != WAITING_FOR_APPROVAL)
        return effects().error("Cannot approve in status: " + currentState().status());

    return effects()
        .transitionTo(TransferWorkflow::executeStep)
        .thenReply("Approved");
}
```

### Concurrent agent calls in a workflow step

```java
private StepEffect askWeatherAndTraffic() throws Exception {
    var weatherFuture = componentClient.forAgent()
        .inSession(sessionId())
        .method(WeatherAgent::query)
        .invokeAsync(currentState().userQuery());

    var trafficFuture = componentClient.forAgent()
        .inSession(sessionId())
        .method(TrafficAgent::query)
        .invokeAsync(currentState().userQuery());

    var weather = weatherFuture.toCompletableFuture().get(30, SECONDS);
    var traffic = trafficFuture.toCompletableFuture().get(30, SECONDS);

    return stepEffects()
        .updateState(currentState().withWeather(weather).withTraffic(traffic))
        .thenTransitionTo(MyWorkflow::suggestStep);
}
```

---

## 8. Event Sourced Entities

```java
@Component(id = "wallet")
public class WalletEntity extends EventSourcedEntity<Wallet, WalletEvent> {

    @Override
    public Wallet emptyState() { return new Wallet("", 0); }

    // Command handler — validates and persists events
    public Effect<Done> withdraw(int amount) {
        if (currentState().balance() < amount)
            return effects().error("Insufficient balance");

        return effects()
            .persist(new WalletEvent.Withdrawn(amount))
            .thenReply(__ -> done());
    }

    // Read-only — routed locally, no primary region required
    public ReadOnlyEffect<Integer> getBalance() {
        return effects().reply(currentState().balance());
    }

    // TTL-based expiry — delete entity automatically after duration
    public Effect<Done> expireOldAccount() {
        return effects()
            .expireAfter(Duration.ofDays(365))
            .thenReply(__ -> done());
    }

    // Event handler — rebuilds state from events (must be pure, no side effects)
    @Override
    public Wallet applyEvent(WalletEvent event) {
        return switch (event) {
            case WalletEvent.Created c  -> new Wallet(commandContext().entityId(), c.initialBalance());
            case WalletEvent.Withdrawn w -> currentState().withdraw(w.amount());
            case WalletEvent.Deposited d -> currentState().deposit(d.amount());
        };
    }
}
```

**Rules:**
- `applyEvent` must be **pure** — no I/O, no side effects, no ComponentClient calls.
- `emptyState()` always override — avoid null checks in handlers.
- `@TypeName` on every event type to ensure serialization stability.

```java
public sealed interface WalletEvent {
    @TypeName("wallet-created")
    record Created(int initialBalance) implements WalletEvent {}

    @TypeName("wallet-withdrawn")
    record Withdrawn(int amount) implements WalletEvent {}
}
```

---

## 9. Key Value Entities

```java
@Component(id = "counter")
public class CounterEntity extends KeyValueEntity<Counter> {

    @Override
    public Counter emptyState() { return new Counter(0); }

    public Effect<Counter> increment(int delta) {
        var newCounter = currentState().increment(delta);
        return effects()
            .updateState(newCounter)
            .thenReply(newCounter);
    }

    public ReadOnlyEffect<Counter> get() {
        return effects().reply(currentState());
    }

    public Effect<Done> delete() {
        return effects().deleteEntity().thenReply(done());
    }

    // Auto-expire after 30 days if no further update
    public Effect<Done> setWithExpiry(Counter value) {
        return effects()
            .updateState(value)
            .expireAfter(Duration.ofDays(30))
            .thenReply(done());
    }
}
```

---

## 10. Views

Views and consumers can be configured to start from a snapshot instead of replaying the full event history. This significantly reduces startup time and resource usage for components that subscribe to high-volume event streams.

```java
@Component(id = "customers-by-name")
public class CustomersByNameView extends View {

    // Table updater — consumes entity events or state changes
    @Consume.FromEventSourcedEntity(CustomerEntity.class)
    public static class CustomersByNameUpdater extends TableUpdater<CustomerEntry> {

        public Effect<CustomerEntry> onEvent(CustomerEvent event) {
            return switch (event) {
                case CustomerEvent.Created c -> effects()
                    .updateRow(new CustomerEntry(c.email(), c.name()));
                case CustomerEvent.NameChanged n -> effects()
                    .updateRow(rowState().withName(n.newName()));
                case CustomerEvent.AddressChanged ignored -> effects().ignore();
            };
        }
    }

    // Query method
    @Query("SELECT * AS customers FROM customers_by_name WHERE name = :name")
    public QueryEffect<CustomerList> getCustomers(String name) {
        return queryResult();
    }

    // Streaming query with live updates
    @Query(value = "SELECT * FROM customers_by_name WHERE city = :city", streamUpdates = true)
    public QueryStreamEffect<CustomerEntry> streamByCity(String city) {
        return queryStreamResult();
    }
}
```

**Key rules:**
- `@Component` id must be **stable** — changing it rebuilds the entire view from scratch.
- Use `@TypeName` on ESE events consumed by views.
- For incompatible changes: create a NEW view class with a new `@Component` id, deploy both, migrate, then remove old.

---

## 11. HTTP Endpoints

```java
@HttpEndpoint("/carts")
@Acl(allow = @Acl.Matcher(principal = Acl.Principal.INTERNET))
public class ShoppingCartEndpoint {

    private final ComponentClient componentClient;

    public ShoppingCartEndpoint(ComponentClient componentClient) {
        this.componentClient = componentClient;
    }

    @Get("/{cartId}")
    public ShoppingCart get(String cartId) {
        return componentClient
            .forEventSourcedEntity(cartId)
            .method(ShoppingCartEntity::getCart)
            .invoke();
    }

    @Post("/{cartId}/items")
    public HttpResponse addItem(String cartId, LineItem item) {
        componentClient
            .forEventSourcedEntity(cartId)
            .method(ShoppingCartEntity::addItem)
            .invoke(item);
        return HttpResponses.created();
    }

    // Error handling
    @Get("/{cartId}/validated")
    public ShoppingCart getValidated(String cartId) {
        if (cartId.isBlank())
            throw HttpException.badRequest("Cart ID cannot be blank");

        return componentClient
            .forEventSourcedEntity(cartId)
            .method(ShoppingCartEntity::getCart)
            .invoke();
    }
}
```

**Rules:**
- No `@Acl` = no one can access the endpoint. Always declare it explicitly.
- Transform domain types to API types before returning — never expose internals.
- `IllegalArgumentException` → 400. Any other exception → 500 in prod (with correlation ID).

### SSE (Server-Sent Events)

```java
@Get("/stream/{city}")
public HttpResponse streamCustomers(String city) {
    var source = componentClient
        .forView()
        .stream(CustomersByCity::continuousCustomersInCity)
        .source(city);

    return HttpResponses.serverSentEvents(source);
}
```

---

## 12. Consumers (Event-Driven)

Like Views, Consumers can be configured to start from snapshots instead of replaying the full event history.

```java
@Component(id = "order-processor")
@Consume.FromEventSourcedEntity(OrderEntity.class)
public class OrderProcessor extends Consumer {

    public Effect onEvent(OrderEvent event) {
        return switch (event) {
            case OrderEvent.Placed placed -> {
                // process order placement
                yield effects().done();
            }
            case OrderEvent.Cancelled ignored -> effects().ignore();
        };
    }
}
```

**Supported sources:**
- `@Consume.FromEventSourcedEntity(MyEntity.class)`
- `@Consume.FromKeyValueEntity(MyEntity.class)`
- `@Consume.FromWorkflow(MyWorkflow.class)`
- `@Consume.FromServiceStream(service = "other-service", id = "stream-id")`
- `@Consume.FromTopic("topic-name")`

**Producer (publish to Kafka/PubSub):**

```java
@Component(id = "order-publisher")
@Consume.FromEventSourcedEntity(OrderEntity.class)
@Produce.ToTopic("orders")
public class OrderPublisher extends Consumer {

    public Effect onEvent(OrderEvent event) {
        return effects().produce(event);
    }
}
```

---

## 13. Multi-Agent Orchestration — Patterns

Two approaches. Choose by whether the flow is deterministic or model-driven. Full pattern detail: section 5.3–5.4.

### 1. AutonomousAgent coordination (dynamic)

When the next step is a model judgment, use `AutonomousAgent` with built-in capabilities (no orchestration code):

- **Delegation** — fan-out/fan-in; retain ownership; synthesize typed results
- **Handoff** (`canHandoffTo`) — transfer ownership of the same task
- **TeamLeadership** — shared backlog + peer messaging
- **Moderation** — turn-taking conversations (scripted or directed)

### 2. Workflow orchestration (deterministic)

When the sequence is fixed in code, use a `Workflow` calling request-based `Agent`s and/or `AutonomousAgent`s (e.g. one LLM call per step).

```
Workflow → Agent / AutonomousAgent  ← sequential or parallel fixed orchestration
Workflow → A2A/ACP → Agents         ← external agent protocols
Agent → Endpoint (HTTP/gRPC)        ← calling external services
Broker → Consumer → Agent           ← event-triggered agents
```

### Forbidden patterns (never use)

```
Agent → MCP Server → Agent    ← creates hidden coupling
Endpoint → Endpoint directly  ← bypasses durable execution
```

---

## 14. Spec-Driven Development (SDD) Workflow

Aligned with **Akka Specify** and the official **akka-sdd** marketplace skill. Prefer
Akka CLI MCP (`akka mcp serve --disable-prompt`) when available for spec/plan/tasks;
otherwise use the `/akka:*` commands in this repo.

### Full cycle

```
/akka:setup         → verify env (Java, Maven, CLI, Akka token)
/akka:discover      → research / probes / findings before a new topic (optional)
/akka:specify       → produce feature spec from natural language
/akka:clarify       → fill gaps, resolve ambiguities
/akka:plan          → technical architecture and implementation plan
/akka:tasks         → itemize work, identify parallel opportunities
/akka:implement     → generate code, tests, configuration
/akka:review        → verify code against spec + constitution (+ code-reviewer tiers)
/akka:checklist     → quality checklist for the active spec (optional)
/akka:build         → compile, test, run locally, exercise endpoints
/akka:inspect       → verify running service against spec at runtime
/akka:analyze       → architecture / gaps report on an existing service
/akka:issues        → open spec/plan/task/review issues summary
/akka:deploy        → deploy to Akka Automated Operations
```

### Spec prompt discipline

```
/akka:specify <feature-name> - <what and why, NO technical implementation details>

Good: "The service manages user accounts. Users authenticate via username/password.
       Users can update their profile and delete their account."

Bad: "Create a KeyValueEntity with fields name and email and an HTTP endpoint
      with GET and POST methods."
```

Plan goes in `/akka:plan` — that is where architecture decisions live.

### Constitution rules (always enforced)

- Akka SDK First — use Akka components, not raw Java concurrency (threads / virtual threads /
  executors), reactive libraries bolted on, or external frameworks for the same job.
- Design Principles — layered architecture (api / application / domain).
- Test Coverage — unit tests for entities, integration tests for endpoints.
- Simplicity — fewest components that correctly solve the problem.

---

## 15. Testing

### Unit test — Entity

```java
@Test
public void testWithdraw() {
    var testKit = EventSourcedEntityTestKit.of(ctx -> new WalletEntity());

    testKit.method(WalletEntity::create).invoke(100);

    var result = testKit.method(WalletEntity::withdraw).invoke(30);
    assertTrue(result.isReply());
    assertEquals(done(), result.getReply());

    assertEquals(70, testKit.getState().balance());
}
```

### Integration test — request-based Agent with mocked model

```java
public class AgentTest extends TestKitSupport {

    private final TestModelProvider modelProvider = new TestModelProvider();

    @Override
    protected TestKit.Settings testKitSettings() {
        return TestKit.Settings.DEFAULT
            .withModelProvider(MyAgent.class, modelProvider);
    }

    @Test
    public void testAgentQuery() {
        modelProvider.fixedResponse("Mocked agent response");

        var result = componentClient
            .forAgent()
            .inSession("test-session")
            .method(MyAgent::query)
            .invoke("Test question");

        assertThat(result).contains("Mocked");
    }
}
```

### Integration test — AutonomousAgent

See section 5.7. Mock with `TestModelProvider` + `AutonomousAgentTools.completeTask` / `handoffTo` / `delegateTo`, then poll `componentClient.forTask(taskId).get(…)` via Awaitility.

### Integration test — Consumer with mocked topic

```java
@Override
protected TestKit.Settings testKitSettings() {
    return TestKit.Settings.DEFAULT
        .withTopicIncomingMessages("orders")
        .withTopicOutgoingMessages("order-results");
}

@Test
public void testOrderProcessing() {
    var ordersTopic = testKit.getTopicIncomingMessages("orders");
    var resultsTopic = testKit.getTopicOutgoingMessages("order-results");

    ordersTopic.publish(new Order("order-1", 100.0), "order-1");

    Awaitility.await().atMost(10, SECONDS).untilAsserted(() -> {
        var result = resultsTopic.expectOneTyped(OrderResult.class);
        assertEquals("order-1", result.getPayload().orderId());
    });
}
```

---

## 16. Code Quality Rules

### Architecture
- Domain classes have **zero** Akka imports.
- Endpoints never call domain layer directly — always via ComponentClient.
- Workflows own deterministic orchestration, retries, compensation, and state transitions.
- AutonomousAgents (**≥ 3.6**) own dynamic multi-agent orchestration via built-in capabilities (section 5).
- Request-based Agents own single-request LLM interactions (section 6).
- Never treat notification streams as source of truth — poll task/entity snapshots.
- Never change a `@Component` id after production deploy (entities lose state; views rebuild).
- **Never manage concurrency with Java threads.** No `new Thread`, `ExecutorService`,
  `ForkJoinPool`, `CompletableFuture.runAsync` / custom pools, `synchronized` for workflow,
  or **virtual threads** (`Thread.startVirtualThread`, structured concurrency) to parallelize
  Akka work. Concurrency, durability, and backpressure are the **runtime’s** job: Entities
  (single-writer), Workflows, Consumers, `invokeAsync` / Effects, timers, AutonomousAgent
  capabilities. Fan-out in a Workflow step may await `invokeAsync` futures the **SDK**
  returned — that is not “rolling your own threads.”

### Entities
- Always override `emptyState()`.
- Always annotate events with `@TypeName`.
- `applyEvent()` must be pure — no I/O, no ComponentClient.
- Never reuse entity IDs after deletion.
- Never make the `@Component` id unstable.

### Views
- Never change `@Component` id after production deploy.
- For incompatible schema changes: new class, new id, two-phase deployment.
- Views are eventually consistent — document this for callers.

### Agents (both kinds)
- Set Workflow step timeout > 30s for LLM calls (they are slow).
- Always define `defaultStepRecovery` in Workflow settings when calling agents from steps.
- Request-based: use `responseConformsTo`; `MemoryProvider.none()` when session history must not persist.
- Autonomous: mandatory `@Component description`; declare tasks via `TaskAcceptance`; put orchestration in capabilities, not `instructions()`; right-size `maxIterationsPerTask`; query task snapshots for truth, not notification streams.
- Autonomous agents are **not** multi-region replicated; tasks are.

### Endpoints
- Every endpoint must have an explicit `@Acl` annotation.
- Never expose internal domain types directly — map to API records.
- Use `HttpResponses` factory methods for consistent response construction.

---

## 17. Architecture Decision Guide

| Question | Answer |
|----------|--------|
| Single LLM Q&A (request-response) | Request-based `Agent` |
| Open-ended / durable typed LLM task | `AutonomousAgent` alone (`runSingleTask`) — **≥ 3.6**; else Workflow + `Agent` |
| Multiple LLM tasks in a fixed sequence | `Workflow` orchestrating Agents (/ AutonomousAgents if ≥ 3.6) |
| Need retry / compensation with fixed steps | `Workflow` |
| Need durable multi-step with model choosing next step | `AutonomousAgent` (**≥ 3.6**); else Workflow + `Agent` |
| Audit trail of all state changes required | `EventSourcedEntity` |
| Simple state, no history needed | `KeyValueEntity` |
| Query multiple entities by attribute | `View` |
| React to entity changes asynchronously | `Consumer` |
| AI with access to domain state | Agent/AutonomousAgent + Entity/View as `@FunctionTool` / `.tools(Class)` |
| Human approval checkpoint | `Workflow.thenPause()` **or** unassigned Autonomous task + `forTask.complete/fail` |
| Dynamic multi-agent coordination | `AutonomousAgent` Delegation / handoff / TeamLeadership / Moderation (**≥ 3.6**) |
| Stream LLM tokens to browser | `StreamEffect` on request-based Agent + SSE |
| Observe AutonomousAgent progress | Notification stream (SSE) **plus** poll task snapshot for truth (stream alone is not enough) |
| New feature from scratch | Use SDD: `/akka:specify` → `/akka:plan` → `/akka:implement` |
| Millions of events/sec from Kafka | `Consumer` + `@Consume.FromTopic` + idempotent entity writes |
| Single entity receiving all writes (hotspot) | Split by sub-key + aggregate in `View` (CQRS) |
| Batch processing with guaranteed completion | `Workflow` with paginated steps + `defaultStepRecovery` |
| Cross-service high-volume propagation | `@Produce.ServiceStream` + `@Consume.FromServiceStream` |
| 99.9999% availability requirement | Multi-region deployment + replicated reads |
| Write anywhere, eventually consistent | Replicated writes (CRDT) on `EventSourcedEntity` |

---

## 18. High-Volume Processing Patterns

This section covers architectural decisions specific to systems requiring high throughput,
large-scale data pipelines, and sustained concurrent workloads.

### Throughput baseline

Akka's actor-based runtime achieves up to **1.4M TPS at 9ms latency** in benchmarks.
The key to reaching this is correct component selection and avoiding blocking patterns.

### Stream processing with Consumers

For continuous, unbounded event streams — Kafka topics, entity event journals, external
broker topics — use `Consumer` components. They run on Akka's streaming runtime, which
handles backpressure, flow control, and exactly-once processing automatically.

```java
// High-volume Kafka consumer with at-least-once delivery
@Component(id = "order-stream-processor")
@Consume.FromTopic("orders-raw")
@Produce.ToTopic("orders-enriched")
public class OrderStreamProcessor extends Consumer {

    private final ComponentClient componentClient;

    public OrderStreamProcessor(ComponentClient componentClient) {
        this.componentClient = componentClient;
    }

    public Effect onOrder(OrderEvent order) {
        // Validate — reject malformed events explicitly
        if (order.amount() <= 0)
            return effects().ignore(); // don't poison the stream

        // Enrich from entity state (non-blocking, actor-routed)
        var customer = componentClient
            .forKeyValueEntity(order.customerId())
            .method(CustomerEntity::get)
            .invoke();

        return effects().produce(new EnrichedOrder(order, customer.tier()));
    }
}
```

**Critical rules for high-volume Consumers:**
- Always handle `effects().ignore()` for events you don't process — never let unhandled
  events stall the stream.
- Consumers are **at-least-once** — implement idempotent handlers or use
  sequence-number deduplication in the entity they write to.
- Never call blocking code inside a Consumer — the streaming runtime is non-blocking.

### Idempotent entity writes (deduplication)

At-least-once delivery means duplicate events will arrive. Always design entity command
handlers to be safe when called more than once with the same input.

```java
@Component(id = "payment")
public class PaymentEntity extends EventSourcedEntity<Payment, PaymentEvent> {

    // Idempotent: second call with same commandId is a no-op
    public Effect<Done> process(ProcessPayment cmd) {
        if (currentState() != null &&
            currentState().commandId().equals(cmd.commandId())) {
            return effects().reply(done()); // already processed — safe to ignore
        }
        return effects()
            .persist(new PaymentEvent.Processed(cmd.commandId(), cmd.amount()))
            .thenReply(__ -> done());
    }
}
```

### Sharding and elasticity

Akka automatically shards stateful components (Entities, Workflows) across cluster nodes.
No configuration needed — the runtime rebalances as nodes are added or removed.

**Design rule**: Entity IDs are the sharding key. Choose IDs that distribute load evenly.
Avoid hotspot IDs (e.g., a single `global-counter` entity that every request writes to).

```java
// Good: distributed sharding — one entity per customer
componentClient.forEventSourcedEntity(customerId).method(...)

// Bad: hotspot — all writes go to one entity instance
componentClient.forEventSourcedEntity("global-aggregator").method(...)
```

For genuinely global aggregations, use a `View` (read-side CQRS) built from events,
not a single write-path entity.

### CQRS for high-read workloads

Separate read and write paths. Entities handle writes; Views handle reads. This allows
both to scale independently.

```java
// Write path — entity handles commands, emits events
@Component(id = "product")
public class ProductEntity extends EventSourcedEntity<Product, ProductEvent> {
    public Effect<Done> updatePrice(BigDecimal newPrice) {
        return effects()
            .persist(new ProductEvent.PriceChanged(newPrice))
            .thenReply(__ -> done());
    }
}

// Read path — view indexes for fast query patterns
@Component(id = "products-by-category")
public class ProductsByCategoryView extends View {

    @Consume.FromEventSourcedEntity(ProductEntity.class)
    public static class Updater extends TableUpdater<ProductRow> {
        public Effect<ProductRow> onEvent(ProductEvent event) {
            return switch (event) {
                case ProductEvent.PriceChanged p ->
                    effects().updateRow(rowState().withPrice(p.newPrice()));
                // handle other events...
            };
        }
    }

    @Query("SELECT * AS products FROM products_by_category WHERE category = :category " +
           "ORDER BY price ASC")
    public QueryEffect<ProductList> getByCategory(String category) {
        return queryResult();
    }
}
```

### Service-to-service eventing (brokerless)

For high-volume inter-service communication within the same Akka project, prefer
service-to-service eventing over Kafka. It avoids broker overhead and is guaranteed
at-least-once within the cluster.

```java
// Producer service — publishes entity events as a stream
@Component(id = "inventory-events")
@Consume.FromEventSourcedEntity(InventoryEntity.class)
@Produce.ServiceStream(id = "inventory_changes")
@Acl(allow = @Acl.Matcher(service = "*"))
public class InventoryEventProducer extends Consumer {

    public Effect onEvent(InventoryEvent event) {
        return switch (event) {
            case InventoryEvent.StockChanged s ->
                effects().produce(new PublicInventoryEvent.StockChanged(s.sku(), s.qty()));
            case InventoryEvent.Reserved ignored -> effects().ignore();
        };
    }
}

// Consumer in another service
@Consume.FromServiceStream(service = "inventory-service", id = "inventory_changes")
public static class InventoryViewUpdater extends TableUpdater<InventoryRow> {
    public Effect<InventoryRow> onEvent(PublicInventoryEvent.StockChanged e) {
        return effects().updateRow(new InventoryRow(e.sku(), e.qty()));
    }
}
```

### Workflow for large-scale durable batch processing

For batch jobs that process millions of records with guaranteed completion, use Workflows
with parallel step execution and built-in recovery.

```java
@Component(id = "batch-processor")
public class BatchWorkflow extends Workflow<BatchState> {

    @StepName("process-batch")
    private StepEffect processBatchStep() {
        var batch = currentState().nextBatch();

        // Fan out — invoke entities for each record in the batch
        var futures = batch.records().stream()
            .map(record -> componentClient
                .forEventSourcedEntity(record.id())
                .method(RecordEntity::process)
                .invokeAsync(record))
            .toList();

        // Collect all results
        futures.forEach(f -> {
            try { f.toCompletableFuture().get(10, SECONDS); }
            catch (Exception e) { throw new RuntimeException("Batch item failed", e); }
        });

        return stepEffects()
            .updateState(currentState().markBatchComplete())
            .thenTransitionTo(
                currentState().hasMoreBatches()
                    ? BatchWorkflow::processBatchStep
                    : BatchWorkflow::finalizeStep
            );
    }
}
```

### Multi-region for high availability

For 99.9999% availability, deploy to multiple regions. Akka replicates entity state
automatically. No code changes required.

```
replicated reads (default):
  - reads served locally in each region (low latency)
  - writes routed to primary region (strong consistency)

replicated writes (CRDT):
  - writes accepted in any region (highest write availability)
  - state is eventually consistent (use only where conflicts are tolerable)
```

**Choosing the replication mode per use case:**

| Use case | Mode |
|----------|------|
| User profiles, orders, accounts | Replicated reads (request-region primary) |
| Geo-homed data (GDPR data pinning) | Replicated reads (pinned-region primary) |
| Real-time counters, leaderboards | Replicated writes (CRDT) |
| Global inventory with strict consistency | Replicated reads + single primary region |

### High-volume decision matrix extension

| Volume pattern | Solution |
|---------------|---------|
| Millions of events/sec from Kafka | `Consumer` + `@Consume.FromTopic` with idempotent entity writes |
| Hot entity (single ID, many writes) | Split into multiple entities by sub-key, aggregate in `View` |
| Fan-out to thousands of entities | `Workflow` step with `invokeAsync` + `CompletableFuture.get` |
| Cross-service event propagation | `@Produce.ServiceStream` + `@Consume.FromServiceStream` |
| Large result sets | `QueryStreamEffect` in View, stream to client via SSE |
| Global low-latency reads | Multi-region deployment + `ReadOnlyEffect` on entities |
| Batch processing with recovery | `Workflow` with paginated steps and `defaultStepRecovery` |

---

## 19. Governance, evaluation, Optimize (version-gated)

### SDK ≥ 3.7 — runtime governance

| Concern | Component / API | Notes |
|---------|-----------------|--------|
| Block/allow model or tool calls | `ModelCallGuardrail`, `AgentResponseGuardrail`, `ToolCallGuardrail` → `Decision` | Replaces deprecated `TextGuardrail` / old sanitizer helpers — **only on ≥3.7** |
| Shared scoring | `Classifier` + `ClassifierClient` | Score once; guardrail/evaluator/sanitizer act on the score |
| Post-interaction judgment | `Evaluator` / `DurableEvaluator` + **ledger** | Runtime binds evaluators in config; records pass/fail |
| PII masking | Scoped **sanitizers** (config + custom) | Keys renamed in 3.7 — follow migration guide |
| Component ACL | SPIFFE identity matching | In addition to service-level `@Acl` |

**Do not** introduce these into a **3.6** codebase in a review. Point to
[migration guide](https://doc.akka.io/reference/migration-guide.html) when the user upgrades.

Docs: [Guardrails](https://doc.akka.io/sdk/agents/guardrails.html),
[Classifiers](https://doc.akka.io/sdk/agents/classifiers.html),
[Evaluators](https://doc.akka.io/sdk/evaluators.html).

### Testing note

- TestKit on **3.7.0+** uses **JUnit 6**.
- **≥ 3.7.2**: evaluation experiments use project `Evaluator` components + ledger — not the removed EvalKit built-in evaluator set.

### Akka Optimize (separate)

Cost/quality routing, shadow experiments, canaries — configure via Optimize/CLI, not by inventing SDK Java APIs. Release line: [Optimize notes](https://doc.akka.io/optimize/release-notes/index.html).

---

## 20. Commercial packaging & pricing (Serverless / BYOC / Self-Hosted)

Full protocol: [reference-pricing.md](reference-pricing.md).

**When the user asks** price, costo, TCO, quote, Serverless vs BYOC vs Self-Hosted/Self-Managed:

1. Read `reference-pricing.md`.
2. **Fetch live** at least: `https://akka.io/pricing`, deployment options
   (`https://doc.akka.io/deployment/index.html`), and AWS Marketplace listing when
   Serverless/units matter.
3. Map the conversational **3** models to the official **5** (add Dedicated / BYOK8s).
4. Quote **only** numbers present on those pages; otherwise say private offer / sales
   and give **cost drivers** (platform vs cloud infra vs LLM vs ops people).
5. Cite URLs + as-of date. Never invent $/hour or $/core from memory.
6. Do not confuse this with Optimize token/routing cost.

---

## Reference

- Version floors: [reference-versions.md](reference-versions.md)
- Pricing / packaging: [reference-pricing.md](reference-pricing.md)
- Release notes: https://doc.akka.io/reference/release-notes.html
- Migration guide: https://doc.akka.io/reference/migration-guide.html
- Autonomous Agents: https://doc.akka.io/sdk/autonomous-agents.html
- Guardrails / Classifiers / Evaluators: under `doc.akka.io/sdk/`
- SDD: https://doc.akka.io/concepts/spec-driven-development.html
- Platform overview: https://akka.io/platform/sdk
- Multi-agent sample: https://github.com/akka-samples/multi-agent
- Marketplace SDD: `npx skills add akka/ai-marketplace --skill akka-sdd`
