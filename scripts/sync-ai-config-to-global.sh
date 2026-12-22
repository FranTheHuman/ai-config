#!/usr/bin/env bash
# Sincroniza skills/agents/commands del repo AI Config a los destinos globales
# de esta máquina (Cursor, Claude Code, OpenCode/Ollama, Agents).
#
# Fuente canónica: este repo (AI Config/).
# No toca upstream AWS/TF (ver sync-aws-agent-toolkit.sh / sync-terraform-skill.sh).
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
[[ -f "$ROOT/skills/akka-sdk/SKILL.md" ]] || { echo "Ejecutá desde AI Config"; exit 1; }

# Skills: mismos árboles para Claude, Agents, OpenCode/Ollama y Cursor.
SKILL_TARGETS=(
  "$HOME/.claude/skills"
  "$HOME/.agents/skills"
  "$HOME/.config/opencode/skills"
  "$HOME/.cursor/skills"
)

# Agents en formato Claude/Cursor (frontmatter Claude Code).
AGENT_TARGETS_CLAUDE=(
  "$HOME/.claude/agents"
  "$HOME/.cursor/agents"
)

# Commands: Claude Code + OpenCode (markdown de slash commands).
COMMAND_TARGETS=(
  "$HOME/.claude/commands"
  "$HOME/.config/opencode/commands"
)

# OpenCode agents usan frontmatter distinto (mode/model/tools). Solo se actualiza
# el cuerpo del prompt; el YAML de OpenCode se conserva.
OPENCODE_AGENTS_DIR="$HOME/.config/opencode/agents"

sync_skill_dirs() {
  echo "→ Skills → ${#SKILL_TARGETS[@]} destinos"
  for d in "$ROOT/skills"/*/; do
    [[ -f "$d/SKILL.md" || -f "$d/SKILLS.md" ]] || continue
    name=$(basename "$d")
    for dest_root in "${SKILL_TARGETS[@]}"; do
      mkdir -p "$dest_root/$name"
      rsync -a --delete --exclude '.git' "${d%/}/" "$dest_root/$name/"
    done
    echo "  ✓ $name"
  done
}

legacy_skill_aliases() {
  # Alias legacy encargo (por si quedó akka-master en config vieja)
  if [[ -d "$HOME/.claude/skills/akka-sdk" && ! -e "$HOME/.claude/skills/akka-master" ]]; then
    ln -sfn akka-sdk "$HOME/.claude/skills/akka-master"
    echo "  ✓ symlink ~/.claude/skills/akka-master → akka-sdk"
  fi
  if [[ -d "$HOME/.agents/skills/akka-sdk" && ! -e "$HOME/.agents/skills/akka-master" ]]; then
    ln -sfn akka-sdk "$HOME/.agents/skills/akka-master"
    echo "  ✓ symlink ~/.agents/skills/akka-master → akka-sdk"
  fi
  # Alias legacy: comandos/agente pedían quarkus-reactive; la skill canónica es quarkus-expert
  if [[ -d "$HOME/.claude/skills/quarkus-expert" && ! -e "$HOME/.claude/skills/quarkus-reactive" ]]; then
    ln -sfn quarkus-expert "$HOME/.claude/skills/quarkus-reactive"
    echo "  ✓ symlink quarkus-reactive → quarkus-expert"
  fi
  if [[ -d "$HOME/.agents/skills/quarkus-expert" && ! -e "$HOME/.agents/skills/quarkus-reactive" ]]; then
    ln -sfn quarkus-expert "$HOME/.agents/skills/quarkus-reactive"
    echo "  ✓ symlink ~/.agents quarkus-reactive → quarkus-expert"
  fi
}

sync_agents_claude_format() {
  echo "→ Agents (formato Claude/Cursor)"
  for dest in "${AGENT_TARGETS_CLAUDE[@]}"; do
    mkdir -p "$dest"
    rsync -a "$ROOT/agents/" "$dest/"
    echo "  ✓ $dest"
  done
}

sync_commands() {
  echo "→ Commands"
  for dest in "${COMMAND_TARGETS[@]}"; do
    mkdir -p "$dest"
    rsync -a "$ROOT/commands/" "$dest/"
    echo "  ✓ $dest"
  done
}

# Actualiza el cuerpo de agents OpenCode sin pisar frontmatter (--- ... ---).
sync_opencode_agent_bodies() {
  [[ -d "$OPENCODE_AGENTS_DIR" ]] || {
    echo "→ OpenCode agents: omitido (no existe $OPENCODE_AGENTS_DIR)"
    return 0
  }
  echo "→ OpenCode agents (cuerpo; se preserva frontmatter)"
  python3 - <<'PY'
import re
from pathlib import Path

repo = Path(__import__("os").environ["ROOT"]) / "agents"
oc_seed = Path(__import__("os").environ["ROOT"]) / "opencode-dist" / "agents"
dest = Path(__import__("os").environ["OPENCODE_AGENTS_DIR"])

def split_fm(text: str):
    if not text.startswith("---\n"):
        return None, text
    m = re.match(r"^---\n(.*?)\n---\n(.*)$", text, re.S)
    if not m:
        return None, text
    return m.group(1), m.group(2)

updated = 0
for src in sorted(repo.glob("*.md")):
    out = dest / src.name
    if not out.exists():
        seed = oc_seed / src.name
        if seed.exists():
            out.write_text(seed.read_text(encoding="utf-8"), encoding="utf-8")
            print(f"  + seed {src.name} (desde opencode-dist/agents)")
        else:
            print(f"  · skip {src.name} (no hay agent OpenCode)")
            continue
    _, src_body = split_fm(src.read_text(encoding="utf-8"))
    oc_fm, _ = split_fm(out.read_text(encoding="utf-8"))
    if oc_fm is None:
        print(f"  ! skip {src.name} (OpenCode sin frontmatter)")
        continue
    out.write_text(f"---\n{oc_fm}\n---\n{src_body.lstrip()}", encoding="utf-8")
    updated += 1
    print(f"  ✓ {src.name}")
print(f"  ({updated} agents OpenCode actualizados)")
PY
}

export ROOT OPENCODE_AGENTS_DIR

sync_skill_dirs
legacy_skill_aliases
sync_agents_claude_format
sync_commands
sync_opencode_agent_bodies

echo
echo "Listo. Fuente: $ROOT"
echo "Destinos skills: ~/.claude/skills, ~/.agents/skills, ~/.config/opencode/skills"
echo "Destinos agents: ~/.claude/agents, ~/.cursor/agents (+ cuerpos OpenCode)"
echo "Destinos commands: ~/.claude/commands, ~/.config/opencode/commands"
echo "Upstream AWS/TF: scripts/sync-aws-agent-toolkit.sh y sync-terraform-skill.sh"
