# AI Config

Configuración personal de **agents**, **skills** y **commands** para cualquier herramienta de IA (Cursor, Claude Code, OpenCode, Ollama/OpenClaw, Encargo, etc.).

Este repo es la **fuente canónica**. Un sync la publica a los directorios globales de la máquina.

> Antes: `claude_config` / “Claude Config”. El contenido ya no es exclusivo de Claude.

## Structure

```
.
├── agents/                  # Definiciones de sub-agentes
│   ├── akka-master.md
│   ├── fe-master.md         # skills: fe-architecture + ui-ux-craft
│   ├── minio-master.md
│   ├── nginx-master.md
│   ├── nodejs-master.md
│   ├── quarkus-master.md
│   ├── quine-master.md
│   ├── react-master.md      # skills: react-best-practices + ui-ux-craft
│   ├── scala-master.md
│   ├── tigerbeetle-master.md
│   ├── aws-architect-master.md
│   ├── terraform-master.md
│   ├── clean-code-master.md
│   ├── design-patterns-master.md
│   ├── agentic-architect.md
│   ├── software-architect-master.md
│   ├── agentic-coding-coach.md
│   └── pekko-master.md
│
├── skills/                  # Bases de conocimiento (SKILL.md + referencias)
│   ├── akka-sdk/
│   ├── fe-architecture/     # arquitectura FE + UX heurístico
│   ├── ui-ux-craft/         # craft visual anti-AI-slop (pareja de FE/React)
│   ├── minio-ops/
│   ├── nginx-ops/
│   ├── nodejs-best-practices/
│   ├── quarkus-expert/
│   ├── quine-architecture/
│   ├── react-best-practices/
│   ├── scala-expert/
│   ├── tigerbeetle-java/
│   ├── aws-architecture/
│   ├── aws-agent-toolkit/
│   ├── terraform-expert/
│   ├── clean-code-expert/
│   ├── design-patterns-expert/
│   ├── agentic-architecture/
│   ├── software-architect/
│   ├── agentic-coding-craft/
│   └── pekko-expert/
│
├── commands/                # Slash commands por dominio
│   ├── akka/                # review, specify, plan, new-component, diagnose, explain, pricing
│   ├── fe/                  # architecture, review, ux-audit, ui-craft, …
│   ├── git/
│   ├── minio/
│   ├── nginx/
│   ├── nodejs/
│   ├── quarkus/
│   ├── quine/
│   ├── react/
│   ├── scala/               # review, new-feature, audit, diagnose, explain
│   ├── tb/
│   ├── aws/
│   ├── terraform/
│   ├── clean-code/          # review, refactor
│   ├── design-patterns/     # choose, review
│   ├── agentic-architecture/# design, review
│   ├── software-architect/  # design, review
│   ├── agentic-coding/      # review, plan
│   └── pekko/               # review, migrate, design
│
└── scripts/                 # Sync global + upstream AWS/Terraform
```

## How it works

| Component | What it does | In this repo | Typical global install |
|-----------|--------------|--------------|------------------------|
| **Agent** | Persona + routing + hard rules | `agents/` | `~/.claude/agents/`, `~/.cursor/agents/` (OpenCode: cuerpo en `~/.config/opencode/agents/`, frontmatter propio) |
| **Skill** | Reglas y patrones de dominio | `skills/<name>/` | `~/.claude/skills/`, `~/.agents/skills/`, `~/.config/opencode/skills/` |
| **Command** | Flujo invocable (`/akka:pricing`, …) | `commands/<domain>/` | `~/.claude/commands/`, `~/.config/opencode/commands/` |

**Consumidores:** Cursor, Claude Code, OpenCode, Ollama vía OpenClaw/runners que lean esas skills.

## Sync global

Tras editar el repo:

```bash
cd "/home/franthehuman/Desktop/ME/AI Config"
bash scripts/sync-ai-config-to-global.sh
```

Publica skills/commands a Claude, Agents y OpenCode; agents a Claude + Cursor; actualiza el **cuerpo** de agents OpenCode sin pisar su frontmatter (`mode` / `model` / `tools`).

Upstream opcional:

- `scripts/sync-aws-agent-toolkit.sh`
- `scripts/sync-terraform-skill.sh`

Validación: `bash scripts/validate-ai-config.sh`

## Install on a new machine

```bash
git clone git@github.com:FranTheHuman/ai-config.git ~/Desktop/ME/AI\ Config
cd ~/Desktop/ME/AI\ Config
bash scripts/sync-ai-config-to-global.sh
```

## Pull latest

```bash
git pull origin main
bash scripts/sync-ai-config-to-global.sh
```

Alias sugerido:

```bash
alias ai-config-sync='cd "/home/franthehuman/Desktop/ME/AI Config" && git pull && bash scripts/sync-ai-config-to-global.sh'
```

## Add a skill

```bash
mkdir -p skills/my-skill
# crear skills/my-skill/SKILL.md con frontmatter name/description
bash scripts/sync-ai-config-to-global.sh
git add skills/my-skill/ && git commit -m "feat(skills): add my-skill" && git push
```

## Add an agent

```bash
# agents/my-agent.md — description, tools, skills: [my-skill], hard rules
bash scripts/sync-ai-config-to-global.sh
git add agents/my-agent.md && git commit -m "feat(agents): add my-agent" && git push
```

## Add a command

```bash
mkdir -p commands/my-domain
# commands/my-domain/my-command.md
bash scripts/sync-ai-config-to-global.sh
git add commands/my-domain/ && git commit -m "feat(commands): add /my-domain:my-command" && git push
```

## Current agents

| Agent | Specialty |
|-------|-----------|
| `akka-master` | Akka Agentic Platform SDK — Agents, Workflows, Entities, Views, SDD, pricing |
| `fe-master` | Frontend architecture + UX/UI craft (`fe-architecture` + `ui-ux-craft`) |
| `minio-master` | MinIO on VPS — health, buckets, access control, SDK, migration |
| `nginx-master` | Nginx reverse proxy — TLS, hardening, rate limiting, Fail2ban |
| `nodejs-master` | Node.js / Express APIs, async patterns, validation, Docker |
| `quarkus-master` | Quarkus reactive — Mutiny, Panache, Kafka, GraalVM |
| `quine-master` | Quine streaming graph — standing queries, ingest, modeling |
| `react-master` | React 19 + UI craft (`react-best-practices` + `ui-ux-craft`) |
| `scala-master` | Scala 3.9/3.3 LTS & 2.13 — FP, ADTs, Direct-style (Ox/Tapir), Cats Effect, ZIO, Akka/Pekko, Spark |
| `tigerbeetle-master` | TigerBeetle — modeling, recipes, Java SDK, ops |
| `aws-architect-master` | AWS architecture + Agent Toolkit procedures |
| `terraform-master` | Terraform/OpenTofu — modules, state, CI, safe plan/apply |
| `clean-code-master` | Clean Code, SOLID, code smells, naming, functions, tests |
| `design-patterns-master` | GoF + modern patterns, composition vs inheritance |
| `agentic-architect` | LLM-driven workflows: routing, reflection, agents, multi-agent, HITL |
| `software-architect-master` | System design, ADRs, NFRs, scalability, distributed trade-offs |
| `agentic-coding-coach` | Human-AI collaboration: planning, context, verification, ownership |
| `pekko-master` | Apache Pekko — actors, streams, cluster, persistence, HTTP/gRPC, Akka 2.6 migration |

## Current skills

| Skill | Covers |
|-------|--------|
| `akka-sdk` | SDK components, SDD, testing, deployment, Serverless/BYOC/Self-Hosted pricing |
| `fe-architecture` | Rendering, atomic design, a11y, conversion UX (pareja: `ui-ux-craft`) |
| `ui-ux-craft` | Craft visual anti-AI-slop, tipografía, composición, motion — siempre con FE/React |
| `minio-ops` | Ops, bucket policies, S3 SDK, backup, migration |
| `nginx-ops` | Hardened Nginx, TLS, headers, rate limiting, CVE tracking |
| `nodejs-best-practices` | Express, Zod, Pino, Jest, security |
| `quarkus-expert` | Mutiny, Hibernate Reactive, Panache, Kafka/Pulsar |
| `quine-architecture` | Three-Part System, IDs, idempotency |
| `react-best-practices` | React 19, Zustand, TanStack Query, Compiler (pareja: `ui-ux-craft`) |
| `scala-expert` | Scala 3/2 version lock, FP & nrinaudo best practices, performance, sbt 1/2, ecosystem routing |
| `tigerbeetle-java` | Java SDK, batches, errors |
| `aws-architecture` | Architecture with mandatory OSS comparison |
| `aws-agent-toolkit` | Router for official AWS Agent Toolkit skills + MCP |
| `terraform-expert` | Router + integration (CFN, sync Babenko upstream) |
| `clean-code-expert` | Clean Code, SOLID, smells, naming, functions, classes, error handling, tests |
| `design-patterns-expert` | Pattern selection and trade-offs (GoF + modern idioms + composition vs inheritance) |
| `agentic-architecture` | Agentic system patterns: controlled flows, router, parallel, reflection, HITL, agents, multi-agent, MCP |
| `software-architect` | System architecture, ADRs, NFRs, scalability, resilience, tech selection |
| `agentic-coding-craft` | Planning, context, verification, parallelization, collaboration, ownership with AI agents |
| `pekko-expert` | Apache Pekko fork of Akka 2.6: typed/classic actors, streams, cluster, persistence, HTTP/gRPC, connectors, MCP/A2A backends |

## Current commands

| Domain | Commands |
|--------|----------|
| `akka` | `/akka:review`, `specify`, `plan`, `new-component`, `explain`, `diagnose`, `pricing` |
| `fe` | `/fe:review`, `architecture`, `ux-audit`, `ui-craft`, `explain`, `diagnose` |
| `git` | `/git:commit`, `/git:commit-es` |
| `minio` | `/minio:health`, `backup`, `migrate`, `sdk`, `diagnose` |
| `nginx` | `/nginx:review`, `setup`, `harden`, `add-service`, `diagnose` |
| `nodejs` | `/nodejs:review`, `scaffold`, `new-feature`, `explain`, `diagnose` |
| `quarkus` | `/quarkus:review`, `new-endpoint`, `new-entity`, `explain`, `diagnose` |
| `quine` | `/quine:review`, `design`, `model`, `standing-query`, `deploy` |
| `react` | `/react:review`, `scaffold`, `new-feature`, `explain`, `diagnose` |
| `scala` | `/scala:review`, `new-feature`, `audit`, `diagnose`, `explain` |
| `tb` | `/tb:review`, `scaffold`, `model`, `recipe`, `explain` |
| `aws` | `/aws:setup`, `implement`, `costs` |
| `terraform` | `/terraform:review`, `plan-safe`, `module` |
| `clean-code` | `/clean-code:review`, `refactor` |
| `design-patterns` | `/design-patterns:choose`, `review` |
| `agentic-architecture` | `/agentic-architecture:design`, `review` |
| `software-architect` | `/software-architect:design`, `review` |
| `agentic-coding` | `/agentic-coding:review`, `plan` |
| `pekko` | `/pekko:review`, `migrate`, `design` |

### AWS Agent Toolkit (global)

```bash
bash scripts/sync-aws-agent-toolkit.sh
```

Instala skills oficiales de [aws/agent-toolkit-for-aws](https://github.com/aws/agent-toolkit-for-aws) en `~/.claude/skills` y `~/.agents/skills`.

### Terraform (Babenko)

```bash
bash scripts/sync-terraform-skill.sh
```

Instala `terraform-skill` desde [antonbabenko/terraform-skill](https://github.com/antonbabenko/terraform-skill) y el router `terraform-expert` de este repo.
