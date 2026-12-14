#!/usr/bin/env bash
# migrate-to-opencode.sh
# Migra agents / skills / commands de Claude Code → OpenCode (formato válido).
# Destino por defecto: ~/.config/opencode/
#
# Uso:
#   bash migrate-to-opencode.sh
#   bash migrate-to-opencode.sh --dry-run
#   SRC="/ruta/claude" DST="/ruta/opencode" bash migrate-to-opencode.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="${SRC:-$SCRIPT_DIR}"
DST="${DST:-$HOME/.config/opencode}"
DRY_RUN=0
DEFAULT_MODEL="${OPENCODE_MODEL:-opencode-go/kimi-k2.7-code}"
TS="$(date +%Y%m%d_%H%M%S)"

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    -h|--help)
      sed -n '2,12p' "$0"
      exit 0
      ;;
  esac
done

log()  { printf '→ %s\n' "$*"; }
ok()   { printf '  ✓ %s\n' "$*"; }
warn() { printf '  ! %s\n' "$*" >&2; }
die()  { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

need() { command -v "$1" >/dev/null 2>&1 || die "Falta dependencia: $1"; }

need python3
need rsync
python3 -c 'import yaml' 2>/dev/null || die "Falta PyYAML: pip install --user pyyaml"

[[ -d "$SRC/agents" ]]  || die "No existe $SRC/agents"
[[ -d "$SRC/skills" ]]  || die "No existe $SRC/skills"
[[ -d "$SRC/commands" ]] || die "No existe $SRC/commands"

log "SRC=$SRC"
log "DST=$DST"
log "MODEL=$DEFAULT_MODEL"
[[ "$DRY_RUN" -eq 1 ]] && log "MODO DRY-RUN (no escribe)"

run() {
  if [[ "$DRY_RUN" -eq 1 ]]; then
    printf '  [dry-run] %s\n' "$*"
    return 0
  fi
  "$@"
}

# ─── Backup ───────────────────────────────────────────────────────────────────
backup_dst() {
  if [[ ! -d "$DST" ]]; then
    run mkdir -p "$DST"
    return
  fi
  local bak="${DST}.bak.${TS}"
  log "Backup de config actual → $bak"
  if [[ "$DRY_RUN" -eq 1 ]]; then
    ok "(dry-run) backup omitido"
    return
  fi
  # Copia selectiva: no node_modules
  mkdir -p "$bak"
  for item in agents skills commands opencode.jsonc opencode.json; do
    if [[ -e "$DST/$item" ]]; then
      cp -a "$DST/$item" "$bak/"
    fi
  done
  ok "backup listo"
}

# ─── Colores Claude → hex OpenCode ────────────────────────────────────────────
# blue orange purple green yellow cyan pink red

# ─── Convertir un agente ──────────────────────────────────────────────────────
convert_agent() {
  local src_file="$1"
  local dest_dir="$2"
  python3 - "$src_file" "$dest_dir" "$DEFAULT_MODEL" <<'PY'
import sys, re, pathlib, yaml

src = pathlib.Path(sys.argv[1])
dest_dir = pathlib.Path(sys.argv[2])
default_model = sys.argv[3]
text = src.read_text(encoding="utf-8")

if not text.startswith("---"):
    raise SystemExit(f"Sin frontmatter: {src}")

parts = text.split("---", 2)
if len(parts) < 3:
    raise SystemExit(f"Frontmatter inválido: {src}")

fm = yaml.safe_load(parts[1]) or {}
body = parts[2].lstrip("\n")

COLORS = {
    "blue": "#2196F3",
    "orange": "#FF9800",
    "purple": "#9C27B0",
    "green": "#4CAF50",
    "yellow": "#F9A825",
    "cyan": "#00BCD4",
    "pink": "#E91E63",
    "red": "#E53935",
    "accent": "accent",
    "primary": "primary",
    "secondary": "secondary",
    "success": "success",
    "warning": "warning",
    "error": "error",
    "info": "info",
}

name = fm.get("name") or src.stem
description = fm.get("description")
if not description:
    raise SystemExit(f"Falta description en {src}")
description = " ".join(str(description).split())

skills = fm.get("skills") or []
if isinstance(skills, str):
    skills = [skills]

color_raw = str(fm.get("color") or "accent").strip().lower()
if re.fullmatch(r"#[0-9a-fA-F]{6}", color_raw):
    color = color_raw
else:
    color = COLORS.get(color_raw, "#607D8B")

# Model: sonnet/opus/haiku → OpenCode Go default
model = str(fm.get("model") or default_model)
if "/" not in model or model in {"sonnet", "opus", "haiku", "inherit"}:
    model = default_model

# Tools Claude list → OpenCode object
tools_in = fm.get("tools")
tools = {"write": True, "edit": True, "bash": True, "skill": True}
if isinstance(tools_in, dict):
    tools.update({k: bool(v) for k, v in tools_in.items()})
elif isinstance(tools_in, str):
    names = {t.strip().lower() for t in tools_in.split(",")}
    # Claude Read/Glob/Grep no se mapean 1:1; write/edit/bash sí
    tools = {
        "write": "write" in names,
        "edit": "edit" in names,
        "bash": "bash" in names,
        "skill": True,
    }

permission = {"skill": {"*": "deny"}}
for sk in skills:
    permission["skill"][str(sk)] = "allow"
# Permitir skill genérica si no hay lista
if not skills:
    permission = {"skill": {"*": "allow"}}

# Body: reemplazar frase de preload Claude por instrucción OpenCode skill tool
skill_hint = ""
if skills:
    listed = ", ".join(f"`{s}`" for s in skills)
    skill_hint = (
        f"\n\n## OpenCode skills\n"
        f"Domain knowledge is NOT preloaded. When you need it, call the skill tool:\n"
    )
    for s in skills:
        skill_hint += f"- `skill({{ name: \"{s}\" }})`\n"
    skill_hint += f"Preferred skills for this agent: {listed}.\n"

body_new = body
# Claude wraps mid-sentence: "has been\npreloaded — ... decision."
body_new = re.sub(
    r"Your\s+skill\s+file\s+has\s+been\s+preloaded[\s\S]*?for\s+every\s+decision\.",
    "Load your domain skill via the skill tool before making decisions.",
    body_new,
    count=1,
    flags=re.IGNORECASE,
)
body_new = re.sub(
    r"Your\s+skill\s+file\s+has\s+been\s+preloaded[\s\S]*?authoritative\s+source[\s\S]*?\.",
    "Load your domain skill via the skill tool before making decisions.",
    body_new,
    count=1,
    flags=re.IGNORECASE,
)
# Rutas Claude → hint OpenCode
body_new = re.sub(
    r"`?~/?\.claude/skills/([^/`\s]+)/SKILL\.md`?",
    r'skill `\1` (via skill tool)',
    body_new,
)
body_new = re.sub(
    r"`?\.claude/skills/([^/`\s]+)/SKILL\.md`?",
    r'skill `\1` (via skill tool)',
    body_new,
)

if skill_hint and "OpenCode skills" not in body_new:
    # Insertar tras el primer párrafo / intro
    body_new = body_new.rstrip() + skill_hint + "\n"

out_fm = {
    "description": description,
    "mode": "all",
    "model": model,
    "temperature": 0.2,
    "color": color,
    "tools": tools,
    "permission": permission,
}

# Dump YAML frontmatter (block style for tools/permission)
class LitStr(str):
    pass

def represent_str(dumper, data):
    if "\n" in data or len(data) > 90:
        return dumper.represent_scalar("tag:yaml.org,2002:str", data, style=">")
    return dumper.represent_scalar("tag:yaml.org,2002:str", data)

yaml.add_representer(str, represent_str)

fm_dump = yaml.dump(
    out_fm,
    default_flow_style=False,
    allow_unicode=True,
    sort_keys=False,
    width=100,
).rstrip()

out = f"---\n{fm_dump}\n---\n\n{body_new.lstrip()}"
if not out.endswith("\n"):
    out += "\n"

dest_dir.mkdir(parents=True, exist_ok=True)
dest = dest_dir / f"{name}.md"
dest.write_text(out, encoding="utf-8")
print(dest)
PY
}

# ─── Migrar skills ────────────────────────────────────────────────────────────
# OpenCode exige: directorio == name del frontmatter
migrate_skills() {
  local dest_skills="$DST/skills"
  log "Migrando skills → $dest_skills"
  run mkdir -p "$dest_skills"

  local dir skill_file name dest_name
  for dir in "$SRC/skills"/*/; do
    [[ -d "$dir" ]] || continue
    skill_file=""
    if [[ -f "$dir/SKILL.md" ]]; then
      skill_file="$dir/SKILL.md"
    elif [[ -f "$dir/SKILLS.md" ]]; then
      skill_file="$dir/SKILLS.md"
      warn "$(basename "$dir"): SKILLS.md → se normaliza a SKILL.md"
    else
      warn "Saltando $(basename "$dir"): sin SKILL.md"
      continue
    fi

    name="$(python3 - "$skill_file" <<'PY'
import sys, yaml, pathlib
text = pathlib.Path(sys.argv[1]).read_text(encoding="utf-8")
if not text.startswith("---"):
    print("")
    raise SystemExit
fm = yaml.safe_load(text.split("---", 2)[1]) or {}
print(fm.get("name") or "")
PY
)"
    if [[ -z "$name" ]]; then
      warn "Saltando $(basename "$dir"): name vacío en frontmatter"
      continue
    fi

    # Alias conocidos: carpeta Claude distinta del name canónico
    dest_name="$name"
    local out_dir="$dest_skills/$dest_name"
    if [[ "$DRY_RUN" -eq 1 ]]; then
      ok "skill $dest_name (desde $(basename "$dir"))"
      continue
    fi

    mkdir -p "$out_dir"
    # Copiar todo el contenido de la skill
    rsync -a --delete --exclude '.git' "${dir%/}/" "$out_dir/"
    # Normalizar nombre de archivo
    if [[ -f "$out_dir/SKILLS.md" && ! -f "$out_dir/SKILL.md" ]]; then
      mv "$out_dir/SKILLS.md" "$out_dir/SKILL.md"
    fi
    # Asegurar name == dirname
    python3 - "$out_dir/SKILL.md" "$dest_name" <<'PY'
import sys, yaml, pathlib
path = pathlib.Path(sys.argv[1])
want = sys.argv[2]
text = path.read_text(encoding="utf-8")
if not text.startswith("---"):
    raise SystemExit(f"sin frontmatter: {path}")
a, b, c = text.split("---", 2)
fm = yaml.safe_load(b) or {}
fm["name"] = want
if "description" not in fm or not fm["description"]:
    raise SystemExit(f"falta description: {path}")
# Truncar description si excede 1024 (límite OpenCode)
desc = " ".join(str(fm["description"]).split())
if len(desc) > 1024:
    desc = desc[:1021] + "..."
fm["description"] = desc
dump = yaml.dump(fm, default_flow_style=False, allow_unicode=True, sort_keys=False, width=100).rstrip()
path.write_text(f"---\n{dump}\n---{c if c.startswith(chr(10)) else chr(10)+c}", encoding="utf-8")
PY
    ok "skill $dest_name"
  done

  # Alias: commands Claude piden quarkus-reactive pero skill real es quarkus-expert
  if [[ -d "$dest_skills/quarkus-expert" ]]; then
    if [[ "$DRY_RUN" -eq 0 ]]; then
      mkdir -p "$dest_skills/quarkus-reactive"
      cp -a "$dest_skills/quarkus-expert/SKILL.md" "$dest_skills/quarkus-reactive/SKILL.md"
      python3 - "$dest_skills/quarkus-reactive/SKILL.md" <<'PY'
import pathlib, yaml
p = pathlib.Path(__import__("sys").argv[1])
t = p.read_text(encoding="utf-8")
a,b,c = t.split("---", 2)
fm = yaml.safe_load(b) or {}
fm["name"] = "quarkus-reactive"
desc = str(fm.get("description", ""))
if "quarkus-reactive" not in desc:
    fm["description"] = ("Alias of quarkus-expert. " + desc).strip()
dump = yaml.dump(fm, default_flow_style=False, allow_unicode=True, sort_keys=False, width=100).rstrip()
p.write_text(f"---\n{dump}\n---{c}", encoding="utf-8")
PY
    fi
    ok "alias skill quarkus-reactive → quarkus-expert"
  fi

  # Limpiar skills huérfanas (ej. akka-master viejo, tigerbeetle-ops vacío)
  if [[ "$DRY_RUN" -eq 0 ]]; then
    local keep=" akka-sdk aws-agent-toolkit aws-architecture fe-architecture ui-ux-craft minio-ops nginx-ops nodejs-best-practices quarkus-expert quarkus-reactive quine-architecture react-best-practices terraform-expert tigerbeetle-java "
    local d base
    for d in "$dest_skills"/*/; do
      [[ -d "$d" ]] || continue
      base="$(basename "$d")"
      if [[ "$keep" != *" $base "* ]]; then
        warn "Eliminando skill huérfana: $base"
        rm -rf "$d"
      fi
    done
  fi
}

# ─── Migrar commands ──────────────────────────────────────────────────────────
DOMAIN_AGENT=(
  "akka:akka-master"
  "aws:aws-architect-master"
  "fe:fe-master"
  "git:build"
  "minio:minio-master"
  "nginx:nginx-master"
  "nodejs:nodejs-master"
  "quarkus:quarkus-master"
  "quine:quine-master"
  "react:react-master"
  "tb:tigerbeetle-master"
)

agent_for_domain() {
  local d="$1"
  local pair
  for pair in "${DOMAIN_AGENT[@]}"; do
    if [[ "${pair%%:*}" == "$d" ]]; then
      echo "${pair#*:}"
      return
    fi
  done
  echo "build"
}

migrate_commands() {
  local dest_cmd="$DST/commands"
  log "Migrando commands → $dest_cmd"
  run mkdir -p "$dest_cmd"

  if [[ "$DRY_RUN" -eq 0 ]]; then
    # Limpiar solo .md previos de migración (no tocar otras cosas)
    find "$dest_cmd" -maxdepth 1 -type f -name '*.md' -delete 2>/dev/null || true
  fi

  local domain_dir domain cmd_file base out_name agent desc
  for domain_dir in "$SRC/commands"/*/; do
    [[ -d "$domain_dir" ]] || continue
    domain="$(basename "$domain_dir")"
    agent="$(agent_for_domain "$domain")"

    for cmd_file in "$domain_dir"/*.md; do
      [[ -f "$cmd_file" ]] || continue
      base="$(basename "$cmd_file" .md)"
      # OpenCode: /react-review  (Claude era /react:review)
      out_name="${domain}-${base}.md"

      if [[ "$DRY_RUN" -eq 1 ]]; then
        ok "/${domain}-${base} → agent=$agent"
        continue
      fi

      python3 - "$cmd_file" "$dest_cmd/$out_name" "$agent" "$domain" "$base" <<'PY'
import sys, re, pathlib, yaml

src, dest, agent, domain, base = sys.argv[1:6]
text = pathlib.Path(src).read_text(encoding="utf-8")

# Extraer descripción del primer heading
desc = f"{domain}:{base}"
m = re.search(r"^#\s+.+?—\s+(.+)$", text, re.M)
if m:
    desc = m.group(1).strip()
else:
    m = re.search(r"^#\s+(.+)$", text, re.M)
    if m:
        desc = re.sub(r"^/\S+\s*—\s*", "", m.group(1)).strip()

body = text
# Quitar frontmatter Claude si existiera
if body.startswith("---"):
    parts = body.split("---", 2)
    if len(parts) >= 3:
        body = parts[2].lstrip("\n")

# Reescribir rutas de skills Claude → instrucción OpenCode limpia
# Primero frases completas comunes, luego paths sueltos.
body = re.sub(
    r"Apply all rules from\s+`?(?:~/?|\./)?\.claude/skills/([^/`\s]+)/SKILL\.md`?\s*(strictly)?\.?",
    lambda m: f'Apply skill `{m.group(1)}` via the skill tool'
    + (" strictly." if m.group(2) else "."),
    body,
    flags=re.I,
)
body = re.sub(
    r"Apply knowledge from\s+`?(?:~/?|\./)?\.claude/skills/([^/`\s]+)/SKILL\.md`?\.?",
    r'Apply skill `\1` via the skill tool.',
    body,
    flags=re.I,
)
body = re.sub(
    r"Apply\s+`?(?:~/?|\./)?\.claude/skills/([^/`\s]+)/SKILL\.md`?\s*throughout\.?",
    r'Apply skill `\1` via the skill tool throughout.',
    body,
    flags=re.I,
)
body = re.sub(
    r"Read\s+`?(?:~/?|\./)?\.claude/skills/([^/`\s]+)/SKILL\.md`?",
    r'Load skill `\1` via the skill tool',
    body,
    flags=re.I,
)
body = re.sub(
    r"`?(?:~/?|\./)?\.claude/skills/([^/`\s]+)/SKILL\.md`?",
    r'skill `\1` (load via skill tool)',
    body,
)

# Prefijo de instrucciones OpenCode
prefix = (
    f"You are running the OpenCode command /{domain}-{base}.\n"
    f"Use agent context for `{agent}` when relevant.\n"
    f"Arguments from the user (if any): $ARGUMENTS\n\n"
)

# Si el body ya empieza con # heading, dejarlo
out_body = prefix + body.lstrip()

fm = {
    "description": desc[:200],
    "agent": agent,
}
# subtask true para masters (subagentes)
if agent.endswith("-master"):
    fm["subtask"] = True

dump = yaml.dump(fm, default_flow_style=False, allow_unicode=True, sort_keys=False).rstrip()
out = f"---\n{dump}\n---\n\n{out_body}"
if not out.endswith("\n"):
    out += "\n"
pathlib.Path(dest).write_text(out, encoding="utf-8")
print(dest)
PY
      ok "/${domain}-${base} (agent=$agent)"
    done
  done
}

# ─── Migrar agents ────────────────────────────────────────────────────────────
migrate_agents() {
  local dest_agents="$DST/agents"
  log "Migrando agents → $dest_agents"
  run mkdir -p "$dest_agents"

  if [[ "$DRY_RUN" -eq 0 ]]; then
    find "$dest_agents" -maxdepth 1 -type f -name '*-master.md' -delete 2>/dev/null || true
  fi

  local f
  for f in "$SRC/agents"/*.md; do
    [[ -f "$f" ]] || continue
    if [[ "$DRY_RUN" -eq 1 ]]; then
      ok "agent $(basename "$f")"
      continue
    fi
    local out
    out="$(convert_agent "$f" "$dest_agents")"
    ok "$(basename "$out")"
  done
}

# ─── opencode.jsonc ───────────────────────────────────────────────────────────
write_config() {
  local cfg="$DST/opencode.jsonc"
  log "Escribiendo $cfg (multiagente OpenCode Go)"

  if [[ "$DRY_RUN" -eq 1 ]]; then
    ok "(dry-run) config"
    return
  fi

  # Si ya hay config con agent.coder, preservar y solo asegurar schema/model
  if [[ -f "$cfg" ]] && grep -q '"coder"' "$cfg" 2>/dev/null; then
    ok "opencode.jsonc ya tiene multiagente — se conserva"
    return
  fi

  cat > "$cfg" <<EOF
{
  "\$schema": "https://opencode.ai/config.json",
  "share": "disabled",
  "model": "${DEFAULT_MODEL}",
  "default_agent": "build",
  "permission": {
    "skill": {
      "*": "allow"
    }
  },
  "agent": {
    "build": {
      "mode": "primary",
      "model": "${DEFAULT_MODEL}",
      "temperature": 0.2,
      "tools": {
        "write": true,
        "edit": true,
        "bash": true,
        "skill": true
      }
    },
    "plan": {
      "mode": "primary",
      "model": "opencode-go/qwen3.7-plus",
      "temperature": 0.1,
      "tools": {
        "write": false,
        "edit": false,
        "bash": false,
        "skill": true
      }
    },
    "coder": {
      "description": "Primary coding agent (OpenCode Go)",
      "mode": "primary",
      "model": "${DEFAULT_MODEL}",
      "temperature": 0.2,
      "tools": {
        "write": true,
        "edit": true,
        "bash": true,
        "skill": true
      }
    },
    "researcher": {
      "description": "Research/docs agent — read-only web and codebase research",
      "mode": "subagent",
      "model": "opencode-go/deepseek-v4-flash",
      "temperature": 0.8,
      "tools": {
        "write": false,
        "edit": false,
        "bash": false,
        "skill": true
      }
    },
    "debugger": {
      "description": "Debug and testing agent — run tests and apply fixes",
      "mode": "subagent",
      "model": "opencode-go/glm-5.1",
      "temperature": 0.3,
      "tools": {
        "write": true,
        "edit": true,
        "bash": true,
        "skill": true
      }
    }
  }
}
EOF
  ok "opencode.jsonc escrito"
}

# ─── Validación ───────────────────────────────────────────────────────────────
validate() {
  log "Validando con opencode..."
  if ! command -v opencode >/dev/null 2>&1; then
    warn "opencode no está en PATH — saltando validación"
    return
  fi
  if [[ "$DRY_RUN" -eq 1 ]]; then
    return
  fi
  # opencode models fuerza parseo de config/agents
  if opencode models >/tmp/opencode-migrate-models.txt 2>/tmp/opencode-migrate-err.txt; then
    ok "config válida (opencode models OK)"
  else
    warn "opencode reportó errores:"
    sed -n '1,40p' /tmp/opencode-migrate-err.txt >&2 || true
    return 1
  fi
}

summary() {
  log "Resumen"
  if [[ "$DRY_RUN" -eq 1 ]]; then
    ok "dry-run terminado — ejecutá sin --dry-run para aplicar"
    return
  fi
  printf '  agents:   %s\n' "$(find "$DST/agents" -maxdepth 1 -name '*.md' 2>/dev/null | wc -l)"
  printf '  skills:   %s\n' "$(find "$DST/skills" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | wc -l)"
  printf '  commands: %s\n' "$(find "$DST/commands" -maxdepth 1 -name '*.md' 2>/dev/null | wc -l)"

  # Espejo visible en el repo fuente (para revisar en el IDE)
  local export_dir="$SRC/opencode-dist"
  log "Espejo visible → $export_dir"
  rm -rf "$export_dir"
  mkdir -p "$export_dir"
  cp -a "$DST/agents" "$DST/skills" "$DST/commands" "$export_dir/" 2>/dev/null || true
  [[ -f "$DST/opencode.jsonc" ]] && cp -a "$DST/opencode.jsonc" "$export_dir/"
  [[ -f "$DST/opencode.json" ]] && cp -a "$DST/opencode.json" "$export_dir/"
  cat > "$export_dir/LEEME.md" <<EOF
# Espejo de la migración OpenCode

OpenCode lee **solo** \`~/.config/opencode/\`, no esta carpeta.

| Ruta | Formato |
|------|---------|
| \`~/.config/opencode/agents/\` | OpenCode (correcto) |
| \`Claude Config/agents/\` | Claude (origen, no tocar) |
| \`~/.claude/agents/\` | Claude Code CLI |

Verificá: \`head -n 20 ~/.config/opencode/agents/react-master.md\`
EOF

  cat <<EOF

IMPORTANTE — dónde mirar los archivos:
  ✅ OpenCode real:  $DST/agents/
  ✅ Espejo IDE:     $export_dir/agents/
  ❌ Origen Claude:  $SRC/agents/          (sigue en formato Claude a propósito)
  ❌ Claude Code:    ~/.claude/agents/     (no es OpenCode)

Ejemplo frontmatter correcto:
$(head -n 18 "$DST/agents/react-master.md" 2>/dev/null | sed 's/^/  /')

Siguiente:
  1. opencode
  2. /connect  → OpenCode Go (si aún no)
  3. /agents   → debe listar react-master, akka-master, etc.
  4. Probar:   @react-master ...   /react-review

Backup: ${DST}.bak.${TS}
EOF
}

# ─── Main ─────────────────────────────────────────────────────────────────────
main() {
  backup_dst
  migrate_skills
  migrate_agents
  migrate_commands
  write_config
  validate || true
  summary
}

main
