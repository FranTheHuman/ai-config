---
description: Review code for clean code, SOLID, and smells
argument-hint: "[path/to/file or diff]"
---

# /clean-code:review — Clean Code Review

Review the target code against `~/.claude/skills/clean-code-expert/SKILL.md`.

## Instructions

1. Read `~/.claude/skills/clean-code-expert/SKILL.md`.
2. Read the target file(s) or diff.
3. Group findings by area:
   - `[Names]`
   - `[Functions]`
   - `[Comments]`
   - `[Formatting]`
   - `[Objects/DS]`
   - `[Errors]`
   - `[Tests]`
   - `[Classes]`
   - `[Smells]`
4. For each finding: location, problem, and concrete fix.
5. Suggest verification steps: tests, lint, typecheck.

## Output Structure

### Summary
One-sentence verdict on maintainability.

### Findings
```
[Area] Rule
Location: file:line
Problem: ...
Fix: ...
```

### Verification
- Tests to run
- Linters / type checks
