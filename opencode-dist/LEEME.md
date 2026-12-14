# Espejo de la migración OpenCode

OpenCode lee **solo** `~/.config/opencode/`, no esta carpeta.

| Ruta | Formato |
|------|---------|
| `~/.config/opencode/agents/` | OpenCode (correcto) |
| `Claude Config/agents/` | Claude (origen, no tocar) |
| `~/.claude/agents/` | Claude Code CLI |

Verificá: `head -n 20 ~/.config/opencode/agents/react-master.md`
