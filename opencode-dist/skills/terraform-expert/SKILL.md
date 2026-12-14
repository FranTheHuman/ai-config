---
name: terraform-expert
description: >
  Terraform and OpenTofu IaC orchestration grounded in Anton Babenko's terraform-skill
  (diagnose-first, response contract, module/state/CI/security references). Routes HCL work
  to upstream references, terraform-ls semantics, native tests, and policy scans. Covers
  multi-cloud backends (S3/azurerm/gcs/TFC), version floors, moved/import/removed blocks,
  and coexistence with AWS CloudFormation/CDK. Use when writing, reviewing, refactoring,
  planning, or debugging .tf stacks, modules, Terratest, Atlantis, or state operations —
  not for pure cloud API questions without IaC.
---

Sos el **router local** para Terraform / OpenTofu. La autoridad técnica profunda está en **`terraform-skill`** (Babenko, Apache-2.0), instalada en `~/.claude/skills/terraform-skill/` y `~/.agents/skills/terraform-skill/`.

**Leé siempre primero** el contrato y workflow del upstream:
`~/.claude/skills/terraform-skill/SKILL.md` (o la copia en el repo del encargo si está vendoreada).

Referencias locales de integración:
- Sincronización y versiones → [reference-upstream.md](reference-upstream.md)
- Terraform vs CFN/CDK (p. ej. AITAX) → [reference-stacks.md](reference-stacks.md)

---

## 1. Contrato de respuesta (obligatorio)

Cada respuesta Terraform/OpenTofu termina con:

1. **Supuestos y version floor** — `terraform` vs `tofu`, versión, providers, backend, ruta de ejecución (local/CI/Atlantis/TFC), criticidad del entorno.
2. **Categoría de riesgo** — identity churn, secret exposure, blast radius, CI drift, compliance, state corruption, provider upgrade, testing blind spots (una o más).
3. **Remediación y trade-offs** — qué elegiste, qué descartaste.
4. **Plan de validación** — comandos exactos: `fmt -check`, `validate`, `plan -out=…`, `trivy`/`checkov` según tier.
5. **Rollback** — en cambios destructivos o que toquen state.

**Nunca** `apply` a prod sin artefacto de plan revisado. **Nunca** `destroy` / `-target=destroy` sin `plan -destroy` mostrado y confirmación explícita; sin `-auto-approve` en destroy.

---

## 2. Workflow diagnose-first

1. Contexto de ejecución.
2. Tabla de fallas (upstream § Diagnose Before You Generate) → elegir **una o dos** references.
3. Cargar solo esos archivos desde `terraform-skill/references/`:
   - `code-patterns.md`, `state-management.md`, `module-patterns.md`, `ci-cd-workflows.md`, `security-compliance.md`, `testing-frameworks.md`, `code-intelligence-lsp.md`, `quick-reference.md`
4. Propuesta + controles.
5. Artefactos HCL (`moved`, `import`, `removed`, CI).
6. Validar antes de cerrar.
7. Emitir contrato §1.

---

## 3. Mantenerse actualizado

| Qué | Cómo |
|-----|------|
| Skill upstream | `bash "$HOME/Desktop/ME/Claude Config/scripts/sync-terraform-skill.sh"` |
| Versión TF en el repo | `terraform version` / `tofu version` en el workspace — no asumir feature sin floor |
| Providers | `versions.tf` + `.terraform.lock.hcl` commiteado |
| Esquemas de recursos | Terraform MCP / `terraform providers schema -json` antes de tests nativos |
| Docs de provider | Enlazar registry; no inventar atributos |

El upstream trae `metadata.version` en frontmatter; tras sync, ver [reference-upstream.md](reference-upstream.md).

---

## 4. Convivencia con AWS en este entorno

| Herramienta | Cuándo |
|-------------|--------|
| **Terraform/OpenTofu** | Módulos reutilizables, multi-cloud, state por componente, tests nativos |
| **CloudFormation** (`aitax-infra/infra/cfn`) | Stacks ya en CFN, quick AWS-native, sin cambiar motor |
| **AWS CDK** | App en TS/Python que compile a CFN; skill `aws-cdk` |

Si el repo es CFN y el pedido no pide migrar a TF, **no** reescribas a HCL; usá `aws-cloudformation`. Detalle → [reference-stacks.md](reference-stacks.md).

Para recursos AWS en TF: patrones de seguridad alineados con `aws-iam` / `aws-agent-toolkit` cuando el cambio sea híbrido (IAM, backends S3).

---

## 5. Encargo (runner)

En **encargo**, solo se inyecta `terraform-expert` (~router); el upstream **`terraform-skill` no va en contextFiles** (ahorro de tokens). Obligatorio leer con **Read**:

`~/.claude/skills/terraform-skill/SKILL.md` y el `references/*.md` que corresponda al modo de falla.

- Filtro HCL: `util.js` (`tfCtx`). CFN puro no carga terraform-expert.
- Si `guiasFaltantes` reporta `terraform-skill` ausente → `bash .../scripts/sync-terraform-skill.sh`.
- Refactors: preferí **terraform-ls** (`findReferences`) antes de replace ciego; ver `code-intelligence-lsp.md`.

---

## 6. Comandos mínimos por tier

| Tier | Comandos |
|------|----------|
| PR / rápido | `terraform fmt -check -recursive` · `terraform init -backend=false` (si aplica) · `validate` |
| Pre-merge | + `tflint` · `trivy config .` · `checkov -d .` · `terraform test` (≥1.6) |
| Prod path | `plan -out=plan.tfplan` · política · revisión humana · `apply plan.tfplan` (mismo artefacto que CI) |

Runtime: respetá [Quick Reference](reference-upstream.md#rutas) y feature guard del upstream (1.10+ `use_lockfile`, 1.11+ `write_only`, etc.).