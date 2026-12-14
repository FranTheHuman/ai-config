---
description: Estimate or compare Akka Serverless / BYOC / Self-Hosted pricing (live sources)
argument-hint: "[workload or comparison, e.g. Serverless vs BYOC for 2 regions]"
---

## Instructions

1. Read `~/.claude/skills/akka-sdk/reference-pricing.md` and skill §20.
2. **Fetch live** (same turn) at least:
   - https://akka.io/pricing
   - https://doc.akka.io/deployment/index.html
   - https://aws.amazon.com/marketplace/pp/prodview-j3asensxpwrby (when Serverless/units matter)
   Use WebFetch/WebSearch if available; else `curl -fsSL`.
3. Parse `$ARGUMENTS` for workload assumptions (regions, RPS, agent volume, cloud). If missing, state defaults clearly.
4. Map conversational **3** models (Serverless, BYOC, Self-Hosted/Self-Managed) to official **5** (add Dedicated, BYOK8s).
5. **Never invent** unit rates. Quote only what the live pages show; otherwise mark **private offer** and give cost drivers.
6. Separate: Akka platform fee | customer cloud infra | LLM/inference | human ops.
7. Do not confuse Optimize (model routing) with hosting billing.

## Output Structure

**As of:** `<UTC date>` — sources: `<urls fetched>`

### Comparison (3 + notes)
| Model | Who runs / who pays infra | Public rates found? | Drivers / numbers |
|-------|---------------------------|---------------------|-------------------|
| Serverless | … | … | … |
| BYOC | … | … | … |
| Self-Hosted | … | … | … |

### Estimate or recommendation
- Assumptions
- Range or formula (if any)
- Gaps → contact sales / private offer

### Next step
What the user should confirm with Akka or their cloud bill.
