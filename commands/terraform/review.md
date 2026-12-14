# /terraform:review — Revisión IaC Terraform/OpenTofu

Revisión diagnose-first con contrato de respuesta Babenko y escaneos de seguridad.

## Instructions

1. Cargá `terraform-expert` y leé `~/.claude/skills/terraform-skill/SKILL.md` § Response Contract.
2. Identificá runtime (`terraform`/`tofu`), versión, providers y backend del repo.
3. Ejecutá o pedí: `fmt -check -recursive`, `validate`, `trivy config .`, `checkov -d .` (según lo que exista en el proyecto).
4. Clasificá hallazgos por categoría de riesgo (identity churn, secrets, blast radius, CI drift, etc.).
5. Referenciá `terraform-skill/references/` solo para categorías presentes.

## Output format

`[CRITICAL]` / `[WARNING]` / `[SUGGESTION]` con archivo:línea, remedio, comando de verificación.
Cerrar con los 5 puntos del Response Contract.