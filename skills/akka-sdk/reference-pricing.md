---
name: akka-sdk-pricing
description: >
  Commercial packaging and pricing methodology for Akka runtimes (Serverless,
  BYOC, Self-Hosted/Self-Managed, plus Dedicated/BYOK8s). Read on any price,
  TCO, quote, or "cuánto cuesta" question. Never invent unit rates from memory.
---

# Akka commercial packaging & pricing (live protocol)

**Optimize ≠ hosting bill.** Optimize is model routing / experiments. This file is
**how you run and pay for the platform** (Serverless / BYOC / Self-Hosted, etc.).

**Hard rule:** never invent $/hour, $/core, or $/token for Akka platform fees from
training memory. Always **fetch live sources** in the same turn before quoting numbers.
If a rate is not published, say **quote / private offer** and give **cost drivers** only.

## Canonical sources (fetch these)

| Priority | URL | What you get |
|----------|-----|----------------|
| 1 | https://akka.io/pricing | Vendor pricing page / calculators / marketing economics |
| 2 | https://aws.amazon.com/marketplace/pp/prodview-j3asensxpwrby | Marketplace packaging: Serverless vs BYOC vs Self-Hosted; units/overage if listed |
| 3 | https://doc.akka.io/deployment/index.html | Official **5** deployment options + who pays infra |
| 4 | https://doc.akka.io/about/how-akka-runs.html | Short option map |
| 5 | https://doc.akka.io/deployment/technical-overview/serverless.html | Serverless pay-as-you-go semantics |
| 6 | https://doc.akka.io/deployment/technical-overview/byoc.html | BYOC in customer cloud account |
| 7 | https://console.akka.io / register pages | Trial / free-hour offers if stated |
| 8 | https://akka.io/contactus | Required path when BYOC / Self-Hosted need a private offer |

Use WebFetch / WebSearch when available; otherwise `curl -fsSL` the URLs above.
Cite the URL and **fetch date (UTC)** in the answer. Prefer primary Akka/AWS pages over
third-party blogs.

## Map: “3 formas” ↔ docs oficiales

Customers and AWS Marketplace often say **three** operation models. Docs list **five**.
Always explain both when estimating.

| Conversational (3) | Docs / AAO (5) | Who operates platform | Whose cloud / who pays infra | Tenancy | How Akka is sold (typical) |
|--------------------|----------------|----------------------|------------------------------|---------|----------------------------|
| **1. Serverless** | Serverless | Akka (AAO) | Akka’s account — you pay **Akka** pay-as-you-go (card / Marketplace) | Multi-tenant | Public list + usage; Marketplace overage units point to akka.io/pricing |
| **2. BYOC** | BYOC (+ often **BYOK8s**, **Dedicated**) | Akka (AAO) | **Your** AWS/Azure/GCP — you pay **hyperscaler** for infra; Akka platform fee via **private offer** | Single-tenant | Private offer; data stays in your env (Federation Plane still for deploy/keys) |
| **3. Self-Hosted / Self-Managed** | Self-managed | **You** | Infra you choose — you pay provider + ops; Akka license/support via **private offer** | Yours | Private offer; you supply K8s/K3s, DB, storage |

**Dedicated** = single-tenant region in **Akka’s** account (Akka bills the region).  
**BYOK8s** = BYOC where **you** provide the Kubernetes cluster.  
Same SDK binary across options — pricing changes with **ops model**, not with Entities vs Workflows.

## Cost drivers (use these even when rates are unpublished)

Ask / assume explicitly; mark assumptions.

### Shared (all models)
- Regions / multi-region replication
- Peak vs average load (entities, workflows, consumers, agent tasks)
- LLM / inference spend (**separate** from Akka platform unless the quote bundles it)
- Optimize / experiments (product line separate from SDK BOM)
- Support tier / SLA in the commercial agreement

### 1. Serverless
- Pay-as-you-go; often **per-hour** granularity (confirm on live Marketplace / pricing page)
- Trial / free hours if still advertised (e.g. Marketplace historically: hours without card — **re-verify**)
- Scale-to-zero claims → idle should not accrue compute **if** the live page still says so
- Billable “unit” on Marketplace may map to usage/AI consumption — **only quote if the live page defines it**
- You do **not** price customer VPC nodes for the Akka control/data plane (Akka runs it)

### 2. BYOC (and BYOK8s / compare Dedicated)
- **Two bills:** (A) hyperscaler infra in your account, (B) Akka platform / AAO (usually private offer)
- Infra drivers: K8s nodes, load balancers, disks, networking, multi-AZ, observability, ACR/registry
- BYOK8s: you already pay the cluster; estimate remaining Akka-managed pieces + Akka fee
- Dedicated: no customer VPC for the region, but Akka region fee — still usually not a public sticker
- Prefer AWS/Azure/GCP pricing calculators for **(A)**; never invent **(B)**

### 3. Self-Hosted / Self-Managed
- Full infra + **your** ops (people, on-call, upgrades, certs, DR)
- License / support: private offer — do not invent per-core prices
- Include human ops cost in TCO if the user wants a real comparison vs Serverless/BYOC

## Answer protocol (mandatory)

1. **Fetch** sources 1–3 at minimum (and Marketplace when Serverless/units matter).
2. State **as-of date** and which URLs were read.
3. Structure the reply:
   - Comparison table for the **3** (and note Dedicated/BYOK8s if relevant)
   - Numbers **only** if published on those pages
   - Otherwise: **“sin tarifa pública — private offer / contact sales”** + driver-based TCO sketch
4. Separate lines: **Akka platform** vs **cloud infra** vs **LLM/inference** vs **ops people**.
5. If the user gives workload (RPS, agent tasks/day, regions), produce a **range or formula** with assumptions — still no invented Akka unit rates.
6. Never present a blog’s old Hobby/$10 plans as current without live confirmation (those were retired).

## What “consulta de precios actualizada” can and cannot do

| Can | Cannot |
|-----|--------|
| Refresh packaging, free-hour offers, Marketplace dimensions from live pages | Guarantee BYOC/Self-Hosted sticker prices (usually sales) |
| Compare TCO drivers Serverless vs BYOC vs Self-Managed | Replace an official quote |
| Estimate **customer cloud** infra for BYOC with cloud calculators + assumptions | Invent Akka $/core or $/hour from memory |
| Point to contact / private offer when rates are closed | Conflate Optimize token routing with hosting fees |

## Anti-patterns

- Answering pricing from SDK sections alone
- Using stale cached “Hobby / Priority / Critical” plan prices
- Mixing **Optimize** cost governance with **Serverless hour** billing without labeling both
- Quoting third-party “2026 pricing” aggregators as authoritative over akka.io / AWS Marketplace
