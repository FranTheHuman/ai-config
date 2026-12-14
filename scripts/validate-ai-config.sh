#!/usr/bin/env bash
# validate-ai-config.sh — coherencia AI Config + skills globales requeridas por encargo.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
ENCARGO_CFG="${ENCARGO_CFG:-$HOME/Desktop/ME/encargo/runner/config.json}"
ERR=0

log_ok() { printf '  ✓ %s\n' "$*"; }
log_err() { printf '  ✗ %s\n' "$*" >&2; ERR=1; }

echo "→ Skills en AI Config (SKILL.md + name frontmatter)"
for dir in "$ROOT/skills"/*/; do
  [[ -d "$dir" ]] || continue
  base=$(basename "$dir")
  if [[ -f "$dir/SKILL.md" ]]; then sf="$dir/SKILL.md"
  elif [[ -f "$dir/SKILLS.md" ]]; then sf="$dir/SKILLS.md"
  else
    log_err "skills/$base sin SKILL.md ni SKILLS.md"
    continue
  fi
  name=$(grep -E '^name:' "$sf" | head -1 | sed 's/^name: *//;s/^> *//' | tr -d '\r')
  if [[ "$name" != "$base" ]] && [[ -n "$name" ]]; then
    log_err "skills/$base: frontmatter name=$name ≠ directorio"
  else
    log_ok "skills/$base"
  fi
done

echo "→ opencode-dist sin carpetas anidadas duplicadas"
if find "$ROOT/opencode-dist/skills" -mindepth 3 -path '*/SKILL.md' 2>/dev/null | grep -q .; then
  find "$ROOT/opencode-dist/skills" -mindepth 3 -path '*/SKILL.md' 2>/dev/null | while read -r f; do
    log_err "anidación sospechosa: $f"
  done
else
  log_ok "opencode-dist/skills (profundidad OK)"
fi

echo "→ Skills globales (upstream)"
GLOBAL_REQUIRED=(terraform-skill aws-agent-toolkit terraform-expert)
for g in "${GLOBAL_REQUIRED[@]}"; do
  if [[ -f "$HOME/.claude/skills/$g/SKILL.md" ]] || [[ -f "$HOME/.agents/skills/$g/SKILL.md" ]]; then
    log_ok "~/.claude|agents: $g"
  else
    log_err "falta global: $g (ejecutá scripts/sync-*.sh)"
  fi
done

echo "→ Peer: terraform-expert requiere terraform-skill"
if [[ -f "$HOME/.claude/skills/terraform-expert/SKILL.md" ]] && [[ ! -f "$HOME/.claude/skills/terraform-skill/SKILL.md" ]]; then
  log_err "terraform-expert sin terraform-skill instalado"
fi

if [[ -f "$ENCARGO_CFG" ]]; then
  echo "→ Encargo config.json skills en disco"
  python3 - "$ENCARGO_CFG" <<'PY'
import json, os, sys
from pathlib import Path
cfg = json.loads(Path(sys.argv[1]).read_text())
home = Path.home()
carpetas = [
    home / ".claude" / "skills",
    home / ".agents" / "skills",
]
names = set()
for eco in cfg.get("ecosystems", {}).values():
    for s in eco.get("skills") or []:
        names.add(s)
    for r in (eco.get("repos") or {}).values():
        for s in r.get("skills") or []:
            names.add(s)
missing = []
aliases = {"akka-sdk": ["akka-master"]}
for n in sorted(names):
    tries = [n] + aliases.get(n, [])
    ok = any(
        (c / d / "SKILL.md").is_file() or (c / d / "SKILLS.md").is_file()
        for c in carpetas for d in tries
    )
    if not ok:
        missing.append(n)
if missing:
    print("  ✗ faltan en encargo:", ", ".join(missing))
    sys.exit(1)
print("  ✓ todas las skills declaradas en encargo existen globalmente")
PY
else
  log_err "no encontré encargo config en $ENCARGO_CFG"
fi

exit "$ERR"