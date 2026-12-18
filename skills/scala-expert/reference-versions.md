---
name: scala-expert-versions
description: >
  Scala 3 LTS / Next and Scala 2.13/2.12 version floors, JDK requirements,
  sbt 1 vs sbt 2 tooling differences, and version-gated language deltas (Dec 2026).
  Read when checking build.sbt, upgrading, migrating 2→3, or choosing greenfield versions.
---

# Scala Version Floors & Tooling (as of Dec 2026)

Sources: [scala-lang.org/download/all.html](https://scala-lang.org/download/all.html), [Scala 3.9 LTS announcement](https://www.scala-lang.org/news/3.9/), [VirtusLab/scala-skill](https://github.com/VirtusLab/scala-skill).

**First** read `scalaVersion` and `crossScalaVersions` in `build.sbt` / `build.mill` / `project.scala` / `pom.xml`, plus `project/build.properties`. Never silently upgrade a repo's Scala line during a review or feature PR.

**Cross-compilation rule:** When `crossScalaVersions` spans multiple lines (e.g. `Seq("2.13.18", "3.3.9")`), shared code in `src/main/scala` MUST compile on the **lowest** version in the list. Isolate version-specific syntax/APIs in `src/main/scala-2` / `src/main/scala-3`.

## Scala lines

| Line | Latest (Dec 2026) | JDK Floor | Status | Use when |
|------|-------------------|-----------|--------|----------|
| **Scala 3.9 LTS** | `3.9.0` | **JDK 17+** (JDK 21+ for Ox/Loom) | **Current LTS** (3+ yr support) | **Greenfield default** for apps and new libraries. |
| **Scala 3.3 LTS** | `3.3.9` | JDK 8+ / 11+ | Maintenance LTS (until ~Sep 2027) | Valid production & widely used library publishing baseline (~56% of Scala 3 libs). **Do not** use 3.4+ features on a 3.3 repo. |
| **Scala 3.10 Next** | `3.10.1` | **JDK 17+** | Scala Next | Only when the repo explicitly tracks Next (expect faster stdlib/language churn). |
| **Scala 3.7 / 3.8** | `3.7.4` / `3.8.4` | 3.7: JDK 8+; **3.8+: JDK 17+** | Superseded Next | Valid if pinned; recommend moving to **3.9 LTS** only when user asks about upgrades. |
| **Scala 2.13** | `2.13.18` | JDK 8+ | Active maintenance | Large production base (Spark 3.5+/4, Play, legacy). Use Scala 2 idioms; **never** emit Scala 3-only syntax unless migrating. |
| **Scala 2.12** | `2.12.21` | JDK 8+ | Maintenance | Legacy Spark 3.x / sbt 1.x plugins. No `LazyList`, no `Using`, no `scala.util.chaining`, `-Ywarn-*` flags. |

**Library publishing note:** Artifacts built with Scala 3.9 LTS can be consumed by 3.9.x and 3.10+, but **cannot** be consumed by Scala 3.3 LTS projects. Keep library builds on 3.3 LTS until downstream consumers move. Scala 2.13 modules consuming Scala 3.3 TASTy artifacts require `-Ytasty-reader`.

## Version-gated language deltas

| Since | Feature / Change | Agent implication |
|-------|------------------|-------------------|
| **Scala 2.13+** | `LazyList`, `scala.util.Using`, `scala.util.chaining.*` (`.pipe`/`.tap`), `-Wunused`/`-Wvalue-discard` | Never emit these on **2.12** repos. |
| **Scala 3.0+** | `enum`, `opaque type`, `given`/`using`, `extension`, `IArray`, union/intersection types, braceless indentation syntax | Use on any Scala 3 repo (respect repo's brace style). Never on Scala 2 or shared 2.13/3 cross-compiled code. |
| **Scala 3.3 LTS** | First LTS baseline; `fewerBraces` stabilized; `-Wunused:all`, `-Wvalue-discard`, `-Wnonunit-statement` | Safe baseline for most Scala 3 libs. Do not assume `-Wnonunit-statement` on 3.0–3.2. |
| **Scala 3.7+** | Named tuples, `@publicInBinary`, `given` syntax refinements | Do **not** emit on Scala 3.3 LTS repos. |
| **Scala 3.8+** | **JDK 17+ required**; SIP-57 `runtimeChecked` (replaces `: @unchecked`); SIP-62 **Better Fors** enabled by default (aliases before generators, fewer redundant `map` calls); capture-checking / safe mode experiments | Prefer `runtimeChecked` over `: @unchecked` **only on ≥ 3.8**. Better Fors cleans up `for`-comprehensions automatically on ≥ 3.8. |
| **Scala 3.9 LTS** | Consolidates 3.4–3.8 as the new LTS baseline | Greenfield default. |

## Strict `scalacOptions` by version

### Scala 3.3+ / 3.9 LTS
```scala
scalacOptions ++= Seq(
  "-deprecation",
  "-feature",
  "-unchecked",
  "-Wunused:all",
  "-Wvalue-discard",
  "-Wnonunit-statement"
  // Optional strict profile (only if repo adopts it):
  // "-Yexplicit-nulls", "-language:strictEquality", "-Werror"
)
```

### Scala 2.13
```scala
scalacOptions ++= Seq(
  "-deprecation",
  "-feature",
  "-unchecked",
  "-Xlint",
  "-Wunused:imports,locals,privates",
  "-Wvalue-discard"
)
```

### Scala 2.12
```scala
scalacOptions ++= Seq(
  "-deprecation",
  "-feature",
  "-unchecked",
  "-Xlint",
  "-Ywarn-unused:imports,locals,privates",
  "-Ywarn-value-discard"
)
```

## Build tools: sbt 2 vs sbt 1 vs Scala CLI

Check `project/build.properties` (`sbt.version=...`):

| Aspect | sbt 1 (`1.10+`) | sbt 2 (`2.x`) |
|--------|-----------------|---------------|
| Server connection | `--client` for thin client | Connects to background server by default — **do not** pass `--client`; `sbt shutdown` resets server env |
| Multi-command CLI | `sbt clean compile test` | One quoted argument: `sbt "clean ; compile ; test"` |
| Test execution | `test` runs all | `test` runs failed/new/affected; `testFull` runs all |
| `build.sbt` syntax | Scala 2.12 DSL | Scala 3 DSL: slash syntax only (`Test / compile`), no postfix calls, bare settings apply to all subprojects (no `ThisBuild /`) |
| Custom tasks | Uncached by default | Cached by default — wrap side-effecting tasks in `Def.uncached` |
| `run` | In-JVM unless `fork := true` | Forked JVM by default (killing sbt doesn't kill the app JVM) |
| Outputs | `target/scala-.../` | `target/out/jvm/scala-.../` |

- **Scala CLI (`scala-cli` / `scala`)**: Preferred for scripts, prototypes, and single-module tools (`//> using scala 3.9.0`, `//> using dep ...`).
- **Mill**: Respect `build.mill` / `build.sc` if present; never replace with sbt.

## Scala 2 → 3 migration notes (when explicitly requested)

1. First upgrade to latest **2.13.x** (`2.13.18`) and fix deprecation warnings (`-Xsource:3`).
2. Cross-compile with `crossScalaVersions` before dropping 2.13.
3. Use `scalac -rewrite -source:3.x-migration` and **Scalafix** (`scala3-migrate`) — do not hand-rewrite thousands of lines blindly.
4. Check macro dependencies (Scala 2 macros don't run in Scala 3; migrate to Scala 3 `inline` / `quoted` macros or updated library versions).
