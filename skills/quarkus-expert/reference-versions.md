---
name: quarkus-versions
description: >
  Quarkus version floors and last-year (2025–2026) deltas that change agent advice.
  Read when upgrading, choosing LTS vs 4.x, or the project's pom.xml is not 3.40 LTS.
---

# Quarkus version floor (as of Dec 2026)

Sources: [releases](https://quarkus.io/releases/), [release blog](https://quarkus.io/blog/tag/release/), [GitHub releases](https://github.com/quarkusio/quarkus/releases).

Do **not** dump every 4–6 week minor into context. **First** read the project BOM; this table is a lookup, not a mandate to upgrade. A 3.15/3.20/3.27 app is judged against **that** line.

## What to run

| Track | Latest community | Java | Use when |
|-------|------------------|------|----------|
| **3.40 LTS** (greenfield default) | 3.40.2 (02 Dec 2026) | 17 / 21 / 25 | Trabajo **nuevo** sin BOM, o cuando el pom **ya** es 3.40. Maintenance **until 30 Sep 2027**. No asumas que COMARB/AITAX están en 3.40. |
| **4.0** (current major) | 4.0.2 (09 Dec 2026) | **21 min**, **25 recommended** | Solo greenfield o upgrade **explícito**. Java 17 **no** soportado. |
| 3.33 LTS | 3.33.5 | 17+ | Solo si el repo todavía no migró; community **until 25 Mar 2027**. |
| 3.27 LTS | 3.27.6.1 | 17+ | **EOL community 24 Sep 2026**. No recomendar para trabajo nuevo. |
| 3.20 LTS | 3.20.6.2 | 17+ | **EOL 28 Mar 2026**. |

Non-LTS minors mueren al siguiente minor. Upgrade path: `quarkus update` (cubre 2.x → 3.40). 4.0: leer [Migration Guide 4.0](https://github.com/quarkusio/quarkus/wiki/Migration-Guide-4.0) antes de tocar código.

## Deltas que cambian reglas de la skill (último año)

| Desde | Cambio | Implicación para el agente |
|-------|--------|----------------------------|
| **3.24+** | Hibernate ORM + Hibernate Reactive en el mismo proyecto (misma PU en 3.27+) | Ya **no** es CRITICAL mezclar extensiones en el app. Sigue siendo CRITICAL mezclar APIs **en el mismo método** (no comparten persistence context). |
| **3.27** | Panache REST data solo con Quarkus REST (`quarkus-rest-*`) | `quarkus-resteasy-*` + rest-data-panache → fallo. Artefactos: `quarkus-rest` / `quarkus-rest-jackson`. |
| **3.35** | `@Transactional` en Hibernate Reactive (`quarkus-reactive-transactions`) | Solo `TxType.REQUIRED`. **No** mezclar con `@WithTransaction` / `@WithSessionOnDemand`. `@Transactional` **ya no implica** `@Blocking`. |
| **3.37 / 3.40** | Hibernate ORM **7.4**, Hibernate Reactive **3.4** | Jakarta Persistence 3.2. PostgreSQL mínimo **14**. No inventar APIs de Hibernate 6. |
| **4.0** | Vert.x 5, Netty 4.2, Jackson **3**, CDI 5, Jakarta REST 4, Hibernate ORM **8** (candidato), Hibernate Reactive **5.1** | Databind: `com.fasterxml.jackson.core`/`databind` → `tools.jackson.core`/`databind`. Anotaciones `com.fasterxml.jackson.annotation` siguen. `import.sql` → `schema.sql` + `data.sql`. PG mínimo de dialecto **16** (Hibernate 8); no bajes el floor de 3.40 (PG 14) a un 4.0. |
| **4.0** | Virtual threads para REST blocking | `quarkus.rest.blocking.signatures.execution.mode=virtual-thread`. Sigue sin combinar `@RunOnVirtualThread` con `@Blocking`/`@NonBlocking`. Event loop para firmas no blocking. |
| **4.0** | Quarkus Data | Panache + Jakarta Data; no reemplazar Panache existente salvo pedido explícito. |

## Qué **no** meter en el prompt

Minors 3.21–3.39 salvo que el `pom` esté ahí: Signals, SPIFFE, SBOM, HTTP/3, Observability Dev UI, GraphQL VT, JAR tree-shaking, PGO. Son opt-in o irrelevantes para COMARB/AITAX típico.

## Greenfield

- Default: **Quarkus 3.40 LTS** + Java **21** + `quarkus-rest-jackson` + un solo stack de persistencia (ORM blocking **o** Hibernate Reactive).
- 4.0 solo si el usuario lo pide: Java 25, Jackson 3 packages, no Java 17.
