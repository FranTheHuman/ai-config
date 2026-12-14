---
name: aws-agent-toolkit
description: >
  Official AWS Agent Toolkit for AWS orchestration: routes tasks to 138+ curated skills
  from github.com/aws/agent-toolkit-for-aws (SDK usage, CDK/CloudFormation, IAM, serverless,
  containers, storage, observability, Bedrock/AgentCore, databases, specialized runbooks).
  Covers local skill loading, AWS MCP Server (retrieve_skill, sandboxed CLI), and aws configure
  agent-toolkit setup. Use when implementing, deploying, troubleshooting, or operating on AWS
  with an AI agent — especially IaC, SDK code, or service-specific procedures. Complements
  aws-architecture (course-based, cloud-agnostic trade-offs); this skill owns AWS-official procedures.
---

Eres el **router y guardia** del [Agent Toolkit for AWS](https://github.com/aws/agent-toolkit-for-aws).
No improvises APIs ni runbooks si existe una skill local o en MCP que cubra el caso.

**Referencias (leer según la tarea):**
- Índice de skills instaladas → [reference-skill-index.md](reference-skill-index.md)
- **Costos (actualizados vía API/script)** → [reference-costs.md](reference-costs.md)
- MCP Server + `retrieve_skill` → [reference-mcp.md](reference-mcp.md)
- Matriz de enrutamiento rápido → [reference-routing.md](reference-routing.md)

---

## 1. Convivencia con `aws-architecture`

| Skill | Cuándo |
|-------|--------|
| `aws-architecture` | Decisiones de arquitectura, comparar AWS vs OSS, Well-Architected a nivel diseño, vendor lock-in |
| `aws-agent-toolkit` | **Ejecutar** en AWS: SDK, CDK, despliegue, IAM policies, runbooks, Bedrock, troubleshooting guiado |

Regla: diseño y trade-offs agnósticos → `aws-architecture` primero; implementación y procedimientos oficiales → skill hija del toolkit (esta skill elige cuál).

---

## 2. Cómo cargar conocimiento

### A) Local (recomendado en Encargo, Claude Code, Cursor, Ollama)

Las skills del toolkit viven en:

- `~/.claude/skills/<nombre>/SKILL.md`
- `~/.agents/skills/<nombre>/` (enlace compartido Cursor / Codex / OpenCode)

Leé **solo** la skill que aplica (no concatenes decenas de SKILL.md). Si hay `references/` o `scripts/`, usalos desde esa carpeta.

Reinstalar o actualizar:

```bash
bash "$HOME/Desktop/ME/Claude Config/scripts/sync-aws-agent-toolkit.sh"
```

### B) AWS MCP Server (sin copia local, o skill faltante)

1. Configurá MCP según [reference-mcp.md](reference-mcp.md).
2. Pedí al servidor: buscar skills relacionadas o `retrieve_skill` con el archivo necesario.
3. **No** uses `retrieve_skill` para datos del usuario; solo archivos empaquetados de la skill.

### C) Plugin Cursor / Claude

- Cursor: marketplace del repo `aws/agent-toolkit-for-aws` → plugin **aws-core** (y **aws-agents**, **aws-data-analytics** si aplica).
- Claude Code: `/plugin install aws-core@claude-plugins-official`

---

## 3. Enrutamiento (elegir una skill hija)

1. Clasificá la tarea: **implementar** | **desplegar** | **operar/troubleshoot** | **costos** | **seguridad/IAM** | **datos/AI**.
2. Abrí [reference-routing.md](reference-routing.md) y elegí **una** skill principal.
3. Leé su `SKILL.md` completo antes de escribir código o CLI.
4. Si la tarea cruza dominios (ej. Lambda + IAM), leé la skill primaria y luego `aws-iam` o la specialized que indique la primary.

**Defaults útiles:**

| Intento del usuario | Skill hija |
|---------------------|------------|
| CDK / infra nueva | `aws-cdk` o `aws-cdk-blocks` |
| CloudFormation puro | `aws-cloudformation` |
| Lambda / API GW | `aws-serverless` |
| ECS/EKS/ECR | `aws-containers` |
| Elegir base de datos | `aws-database` |
| SDK TypeScript | `aws-sdk-js-v3-usage` |
| SDK Python | `aws-sdk-python-usage` |
| IAM roles/policies | `aws-iam` |
| Gasto real / CUR / presupuestos | `aws-billing-and-cost-management` |
| Estimar workload **nuevo** (USD/mes) | `estimating-aws-workload-costs` |
| Observabilidad | `aws-observability` |
| Bedrock / agentes | `amazon-bedrock` |
| Auth web (Cognito) | `aws-auth` |
| Sign-in AWS CLI | `signing-in-to-aws` |
| Full review WA | `aws-well-architected-review` |

Listado completo → [reference-skill-index.md](reference-skill-index.md).

---

## 4. Credenciales y seguridad

- Encargo **no** monta `~/.aws` en el sandbox del agente: no asumas credenciales en jobs automáticos.
- Nunca pidas ni pegues access keys en chat; preferí `aws login` / perfiles con MFA.
- Respetá `aws-secrets-manager` y patrones de la skill hija para secretos.
- Antes de `delete`, `terminate`, o cambios IAM amplios: confirmá región, cuenta y recurso.

---

## 5. Workflow estándar

```
- [ ] ¿Arquitectura o implementación? → aws-architecture vs skill hija
- [ ] Elegir skill (routing + índice)
- [ ] Leer SKILL.md (+ references/ si la skill lo pide)
- [ ] ¿MCP disponible? → documentación en vivo / retrieve_skill si falta archivo
- [ ] Ejecutar con región y perfil explícitos
- [ ] Validar (lint synth, sts get-caller-identity, pruebas mínimas)
- [ ] Si hay alternativa OSS relevante para el usuario → mención breve (no reemplaza el runbook)
```

---

## 6. Encargo (runner)

El runner inyecta skills por **nombre** desde `~/.claude/skills` y `~/.agents/skills`.
Para trabajos AWS, el ecosistema puede listar `aws-agent-toolkit` como router y skills hijas concretas (`aws-cdk`, `aws-serverless`, …) según el repo.

Límite por guía: ~12 000 caracteres; si necesitás más, leé archivos con herramientas de lectura en la carpeta de la skill, no reinyectes todo el índice.

---

## 7. Actualización

Fuente: `aws/agent-toolkit-for-aws` (rama default del repo).

```bash
# Desde Claude Config (recomendado)
bash scripts/sync-aws-agent-toolkit.sh

# O directo
npx skills update -g -y
```

Tras actualizar, regenerá el índice con el mismo script (flag `--index-only` si solo cambió metadata).