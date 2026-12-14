#!/usr/bin/env bash
# sync-aws-agent-toolkit.sh — Instala/actualiza skills oficiales del Agent Toolkit for AWS
# y sincroniza la skill meta aws-agent-toolkit desde Claude Config.
#
# Uso:
#   bash scripts/sync-aws-agent-toolkit.sh
#   bash scripts/sync-aws-agent-toolkit.sh --index-only
#
# Destinos globales: ~/.claude/skills, ~/.agents/skills (Cursor, OpenCode, Encargo/Ollama vía util)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
META_SRC="$CONFIG_ROOT/skills/aws-agent-toolkit"
INDEX_ONLY=0

for arg in "$@"; do
  case "$arg" in
    --index-only) INDEX_ONLY=1 ;;
    -h|--help)
      sed -n '2,14p' "$0"
      exit 0
      ;;
  esac
done

need() { command -v "$1" >/dev/null 2>&1 || { echo "Falta: $1" >&2; exit 1; }; }

sync_meta() {
  local dst_claude="$HOME/.claude/skills/aws-agent-toolkit"
  local dst_agents="$HOME/.agents/skills/aws-agent-toolkit"
  mkdir -p "$dst_claude" "$dst_agents"
  rsync -a --delete \
    --exclude '.git' \
    "$META_SRC/" "$dst_claude/"
  rsync -a --delete \
    --exclude '.git' \
    "$META_SRC/" "$dst_agents/"
  echo "✓ Meta skill aws-agent-toolkit → $dst_claude y $dst_agents"
}

regenerate_index() {
  need python3
  python3 <<'PY'
import os, re, pathlib, tempfile, subprocess

home = pathlib.Path.home()
skills_dir = home / ".claude/skills"
personal = {
    "akka-master", "aws-architecture", "fe-architecture", "minio-ops",
    "nginx-ops", "nodejs-best-practices", "quarkus-expert", "quine-architecture",
    "react-best-practices", "tigerbeetle-java", "aws-agent-toolkit",
}
core_names = set()
clone = pathlib.Path(tempfile.gettempdir()) / "agent-toolkit-for-aws"
core_path = clone / "skills" / "core-skills"
if not core_path.is_dir():
    subprocess.run(
        ["git", "clone", "--depth", "1", "https://github.com/aws/agent-toolkit-for-aws", str(clone)],
        check=True,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
if core_path.is_dir():
    core_names = {p.name for p in core_path.iterdir() if p.is_dir()}

rows = []
for d in sorted(skills_dir.iterdir()):
    if not d.is_dir() or d.name in personal:
        continue
    f = d / "SKILL.md"
    if not f.exists():
        continue
    text = f.read_text(encoding="utf-8", errors="replace")
    desc = ""
    if text.startswith("---"):
        parts = text.split("---", 2)
        if len(parts) >= 3:
            m = re.search(r"^description:\s*>?\s*\n((?:  .+\n)+)", parts[1], re.M)
            if m:
                desc = re.sub(r"\n\s+", " ", m.group(1)).strip()
            else:
                m = re.search(r"^description:\s*(.+)$", parts[1], re.M)
                if m:
                    desc = m.group(1).strip()
    cat = "core" if d.name in core_names else "specialized"
    if len(desc) > 120:
        desc = desc[:120] + "…"
    rows.append((cat, d.name, desc or "—"))

out = pathlib.Path(os.environ["CONFIG_ROOT"]) / "skills" / "aws-agent-toolkit" / "reference-skill-index.md"
lines = [
    "# Índice de skills oficiales (Agent Toolkit for AWS)\n",
    f"Total instaladas localmente: **{len(rows)}** (excluye skills personales).\n",
    "## Core (aws-core)\n",
    "| Skill | Descripción |",
    "|-------|-------------|",
]
for cat, name, desc in rows:
    if cat == "core":
        lines.append(f"| `{name}` | {desc} |")
lines += [
    "\n## Specialized\n",
    "| Skill | Descripción |",
    "|-------|-------------|",
]
for cat, name, desc in rows:
    if cat == "specialized":
        lines.append(f"| `{name}` | {desc} |")
out.write_text("\n".join(lines) + "\n", encoding="utf-8")
print(f"✓ Índice regenerado: {out} ({len(rows)} filas)")
PY
}

if [[ "$INDEX_ONLY" -eq 1 ]]; then
  export CONFIG_ROOT="$CONFIG_ROOT"
  regenerate_index
  sync_meta
  exit 0
fi

need npx
echo "→ Instalando skills desde aws/agent-toolkit-for-aws (global, Claude Code + Cursor)…"
npx skills add aws/agent-toolkit-for-aws/skills \
  -g -a claude-code cursor -s '*' -y --full-depth --copy

export CONFIG_ROOT="$CONFIG_ROOT"
regenerate_index
sync_meta

echo ""
echo "Listo. Plugin Cursor opcional: Settings → Plugins → marketplace aws/agent-toolkit-for-aws → aws-core"
echo "Actualizar después: npx skills update -g -y && bash scripts/sync-aws-agent-toolkit.sh --index-only"