---
name: nodejs-versions
description: >
  Node.js LTS floors and last-year (2025–2026) deltas that change agent advice.
  Read when choosing engines, upgrading, reviewing against engines/Dockerfile,
  or using require(esm), type stripping, Permission Model, Temporal, or native APIs.
---

# Node.js version floor (as of Dec 2026)

Sources: [previous releases](https://nodejs.org/en/about/previous-releases), [release blog](https://nodejs.org/en/blog/release), [GitHub releases](https://github.com/nodejs/node/releases), [Dec 2026 security](https://nodejs.org/en/blog/vulnerability/december-2026-security-releases).

Do **not** dump every fortnightly micro into context. **First** read `package.json` → `engines.node`, `.nvmrc`, `.node-version`, and Dockerfile `FROM node:…`. This table is a lookup, not a mandate to upgrade.

**Ranges:** `engines: ">=24"` means the safe floor is **24**. Do not enable 26-only APIs (Temporal, `permission.drop`) just because 26 satisfies `>=24`. Prefer a Dockerfile / nvm pin when present.

## What to run

| Line | Status (Dec 2026) | Use when |
|------|-------------------|----------|
| **26 LTS** (Lithium) | LTS | Newest LTS; greenfield **optional** if the team wants Temporal / latest V8. |
| **24 LTS** (Krypton) | LTS | **Greenfield default** in this skill (matches many Dockerfiles). |
| **22 LTS** (Jod) | LTS | Valid production; do **not** “fix” a 22 app to 24/26 APIs. |
| **20** (Iron) | **EOL** (24 Mar 2026) | Flag EOL + security risk; upgrade only if the user asks. |
| **18 / older** | EOL | Same: note EOL; no silent major bump. |
| **27** | Alpha | Not for prod advice. |

Production should stay on **Active or Maintenance LTS** and the **latest micro** of that line (security patches).

## Deltas that change skill advice (gate with engines)

| Since | Change | Agent implication |
|-------|--------|-------------------|
| **≥ 22** | Global `WebSocket`, stable `--watch`, `node --run`, `fs.glob` / `fsPromises.glob`, compile cache | Prefer these over polyfills **only if** engines allow ≥22. |
| **≥ 22.12** | `require(esm)` unflagged (sync ESM graphs only) | CJS can `require('./x.mjs')` if no top-level await; else `import()`. Do not tell a Node 20 app this works. |
| **≥ 22.13** | Permission Model **stable** (`--permission`, later renamed from experimental) | Opt-in lockdown; not a default for every Express app. |
| **≥ 22.18** | Type stripping **on by default** (experimental → later stable) | `node file.ts` runs **erasable** TS only; **no** typecheck; ignores `tsconfig` paths. Prod still: `tsc` / build step unless the user opts into strip-only. |
| **≥ 24** | npm **11**, global `URLPattern`, `--permission` (stable naming), test runner awaits subtests, `url.parse()` runtime deprecation | Prefer `URL` / WHATWG; don't introduce `url.parse` in new code on 24+. |
| **≥ 24.12** | Type stripping marked **stable** | Same limits: erasable syntax only. |
| **≥ 25** | Corepack **not** distributed with Node | Don't assume `corepack enable` from the Node install. |
| **≥ 26** | **Temporal** on by default; Undici 8; `writeHeader` **removed** (use `writeHead`); legacy `_stream_*` removed; `--experimental-transform-types` **removed**; `module.register()` runtime-deprecated | Temporal is available — do **not** rewrite working `Date` code unless asked. Don't use transform-types. Don't call removed HTTP/stream APIs. |
| **≥ 26.3** | `process.permission.drop(...)` | Drop grants after init; does not revoke already-open FDs. |

## Security micros (operational, not code style)

- Keep the **same major** the project uses; bump **patch/minor** of that LTS when Node publishes security releases.
- **9 Dec 2026**: patches for **22.x / 24.x / 26.x** (HTTP/2, TLS client cert / IPv6 SAN, crypto PEM DoS, proxy URL redaction, etc.). Advise “update the image / binary to the latest 22/24/26 micro” — do **not** paste CVE lists into every review.

## Greenfield defaults (this skill)

```json
"engines": { "node": ">=24" }
```

```dockerfile
FROM node:24-alpine
```

- TypeScript + `tsc` build for production remains the default.
- Native type stripping / `node --watch` / `--env-file` are fine for **dev** when engines ≥22/20.6+.
- Prefer Node's `node:test` when the repo already uses it; don't migrate Jest↔node:test without a request.

## What **not** to put in every prompt

Odd Current/Alpha minors, full CVE text, V8 engine changelog noise, “upgrade everything to 26” on a healthy 22/24 estate.
