# /aws:costs — Análisis o estimación de costos AWS (datos actualizados)

Gasto en cuenta, optimización o estimación mensual de un diseño, usando APIs y scripts del Agent Toolkit — **sin** inventar precios ni sumar en prosa.

## Instructions

1. Leé `~/.claude/skills/aws-agent-toolkit/reference-costs.md` y elegí la rama correcta.
2. **Gasto real / tendencias / factura** → cargá `aws-billing-and-cost-management/SKILL.md` completo; confirmá **fecha actual** antes de Cost Explorer.
3. **Workload nuevo** (aún no existe en AWS) → `estimating-aws-workload-costs/SKILL.md` y ejecutá sus scripts (`price_usage_lines.py`, etc.).
4. **Solo comparar opciones** (sin USD) → `aws-architecture` con $/$$/$$$ + matriz OSS; si piden cifras, volvé a (2) o (3).
5. Todo cálculo numérico sobre datos de API → script Python; ver `references/deterministic-calculations.md`.
6. Encargo: si el sandbox no tiene credenciales AWS, indicá qué comandos debe correr el operador con perfil (p. ej. `comarb-mock`) o pedí datos exportados (CE CSV).

## Output format

- Skill(s) usadas y fuente de precios (CE / Pricing API / Calculator)
- Periodo y región
- Tabla o reporte del script (no redondeos “de cabeza”)
- Recomendaciones de ahorro priorizadas
- Incertidumbre / lo que falta medir (tags, allocation, etc.)