# Costos AWS — fuente de verdad y enrutamiento

Los montos en USD **cambian** (regiones, modelos, IPv4, descuentos). **Nunca** cites precios de memoria del modelo ni porcentajes del curso como si fueran tarifas vigentes.

## Qué skill usar

| Pregunta del usuario | Skill | Datos actualizados vía |
|----------------------|-------|-------------------------|
| ¿Cuánto **gastamos** / factura / tendencia / spike? | `aws-billing-and-cost-management` | Cost Explorer, CUR, Budgets, Anomaly Detection |
| ¿Cuánto **costará** un diseño nuevo (antes de construir)? | `estimating-aws-workload-costs` | Pricing API + BCM Pricing Calculator (`price_usage_lines.py`) |
| Comparar opciones **sin USD** ($ / $$ / $$$) + OSS | `aws-architecture` | Modelos mentales; **sin** cifras absolutas |
| Optimizar RI / Savings Plans / right-size | `aws-billing-and-cost-management` | CE recommendations, Compute Optimizer |
| Una sola familia con runbook propio (ej. media) | Skill specialized del servicio | Su `references/pricing.md` + Pricing API |

Flujo: leé **`aws-agent-toolkit`** (router) → abrí **una** skill de la tabla → seguí sus `references/` y **scripts**.

## Reglas obligatorias (toolkit oficial)

1. **Fecha actual** — Antes de Cost Explorer, Budgets o SP/RI: obtené la fecha real (no asumas el año del entrenamiento). Ver `aws-billing-and-cost-management` § Critical Rule: Always Check the Current Date.
2. **Cero aritmética mental** — Sumas, %, promedios sobre datos de API: **script** (Python). Ver `references/deterministic-calculations.md`.
3. **Región explícita** — Precios dependen de región; default `us-east-1` solo si el usuario no nombró otra y lo declarás.
4. **Encargo** — El agente en sandbox **no** tiene `~/.aws`; estimaciones en cuenta real las hace el humano o un turno con credenciales fuera del sandbox. Igual podés estimar workloads **planeados** con Pricing API si el runner expone red/credenciales en ese job.

## Comandos de referencia rápida

Gasto por servicio (ajustar fechas; fin exclusivo):

```bash
aws ce get-cost-and-usage \
  --time-period Start=2026-11-01,End=2026-12-01 \
  --granularity MONTHLY \
  --metrics UnblendedCost \
  --group-by Type=DIMENSION,Key=SERVICE
```

Lookup unitario (ver `references/pricing-lookup.md` en la skill de billing):

```bash
aws pricing get-products --service-code AmazonEC2 --region us-east-1 ...
```

Estimación de workload: seguir checklist en `~/.claude/skills/estimating-aws-workload-costs/SKILL.md` (scripts en `scripts/`).

## Encargo / filtros

En `runner/core/util.js`, skills de billing y estimación solo se inyectan si el pedido tiene **señal de costo** (`costo`, `billing`, `presupuesto`, `pricing`, etc.), además de las skills AWS de infra.

## Mantener skills al día

```bash
npx skills update -g -y
bash "$HOME/Desktop/ME/Claude Config/scripts/sync-aws-agent-toolkit.sh" --index-only
```

Las APIs de precios y CE reflejan tarifas al momento de la llamada; actualizar el repo del toolkit trae runbooks y scripts nuevos, no reemplaza las APIs.