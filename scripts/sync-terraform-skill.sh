#!/usr/bin/env bash
# sync-terraform-skill.sh — Instala terraform-skill (Babenko) y copia el router terraform-expert.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
META_SRC="$CONFIG_ROOT/skills/terraform-expert"

need() { command -v "$1" >/dev/null 2>&1 || { echo "Falta: $1" >&2; exit 1; }; }
need npx

echo "→ Instalando antonbabenko/terraform-skill (global)…"
npx skills add antonbabenko/terraform-skill -g -a claude-code cursor -s terraform-skill -y --copy

for dst in "$HOME/.claude/skills/terraform-expert" "$HOME/.agents/skills/terraform-expert"; do
  mkdir -p "$dst"
  rsync -a --delete --exclude '.git' "$META_SRC/" "$dst/"
  echo "✓ terraform-expert → $dst"
done

if [[ -f "$HOME/.claude/skills/terraform-skill/SKILL.md" ]]; then
  ver=$(grep -E '^  version:' "$HOME/.claude/skills/terraform-skill/SKILL.md" 2>/dev/null | head -1 || true)
  echo "Upstream: $ver"
fi

echo "Listo. Agente: terraform-master · Comandos: /terraform:*"