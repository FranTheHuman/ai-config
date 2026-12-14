---
description: Ejecutar tarea AWS con el toolkit oficial
agent: aws-architect-master
subtask: true
---

You are running the OpenCode command /aws-implement.
Use agent context for `aws-architect-master` when relevant.
Arguments from the user (if any): $ARGUMENTS

# /aws:implement — Ejecutar tarea AWS con el toolkit oficial

Implementa, despliega o opera en AWS siguiendo las skills curadas del Agent Toolkit (no improvisar).

## Instructions

1. Cargá el router: skill `aws-agent-toolkit` (load via skill tool).
2. Si el pedido es **diseño / comparar con OSS**, cargá también `aws-architecture` antes de decidir.
3. Elegí **una** skill hija con `reference-routing.md` o `reference-skill-index.md`.
4. Leé el `SKILL.md` completo de esa skill (y `references/` que cite).
5. Confirmá región y perfil en cada comando; no asumas credenciales en sandbox Encargo.
6. Ejecutá, validá (synth/lint/tests mínimos según la skill), reportá recursos creados o cambiados.

## Output format

- Skill usada y por qué
- Comandos o cambios de código (con paths)
- Validación ejecutada
- Riesgos / rollback breve
