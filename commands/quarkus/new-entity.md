# /new-entity — Generate a Panache Entity

Generate a Panache entity + repository matching the **project BOM and persistence stack**
(Hibernate ORM blocking **or** Hibernate Reactive). Apply `~/.claude/skills/quarkus-expert/SKILL.md`.

## Instructions

1. Read `~/.claude/skills/quarkus-expert/SKILL.md`. Read `pom.xml` and **state the Quarkus version**.
2. Parse the arguments to extract: entity name, fields, relationships, and pattern preference.
3. If the pattern is not specified, **default to Repository** (better separation of concerns for new code).
4. Scan `src/main/java/` to match the existing package structure and naming conventions.
5. Scan `pom.xml` and `application.properties`: if the project uses Hibernate ORM (not Reactive), generate `io.quarkus.hibernate.orm.panache` + `@Transactional`, not the reactive variants.
6. Generate all files listed in the Output section.

## Output Files

For an entity named `Book` in package `org.acme.catalog`:

### 1. `Book.java` — the entity
- `@Entity`, fields as public (Active Record) or private with getters (Repository)
- `@Column` constraints where specified
- Relationships with correct fetch strategy for reactive (lazy by default)
- If Active Record: include the 5 most useful static query methods for the domain

### 2. `BookRepository.java` — repository (if Repository pattern)
- `implements PanacheRepository<Book>`
- `@ApplicationScoped`
- Include: findBy[mainField], findAll with Sort, count, at least one paginated query

### 3. `V{n}__create_book.sql` — Flyway migration (if Flyway is in pom.xml)
- CREATE TABLE with correct column types
- Constraints matching the entity annotations
- Sequence if using `@GeneratedValue(SEQUENCE)`

### 4. Brief usage example
Show how to inject and use the repository in a service or endpoint.

## Arguments

Usage: `/new-entity <EntityName> [field:type ...] [--pattern active|repository] [--package org.acme.x]`

Examples:
- `/new-entity Book title:String author:String published:LocalDate`
- `/new-entity Order --pattern active --package org.acme.sales`
- `/new-entity Product name:String price:BigDecimal category:String stock:int --pattern repository`

## Constraints from Skill

- Import the Panache package that matches the project (`hibernate.reactive.panache` **or** `hibernate.orm.panache`), never both in the same class
- Reactive stack: writes `@WithTransaction` / `Panache.withTransaction()`; reads `@WithSession`
- ORM blocking stack: writes `@Transactional`; do **not** emit `@WithSession` / `@WithTransaction`
- Do NOT generate `listAll()` without a page limit warning comment
- Generated IDs use `PanacheEntity` (auto Long ID) unless the user specifies otherwise
