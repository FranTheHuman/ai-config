# AWS MCP Server (Agent Toolkit)

Documentación: [AWS MCP Server user guide](https://docs.aws.amazon.com/aws-mcp/latest/userguide/what-is-mcp-server.html).

## Prerrequisitos

- [uv](https://docs.astral.sh/uv/) instalado (`uvx` en PATH)
- Cuenta AWS; credenciales vía `aws login` / perfil configurado para llamadas API

## Configuración mínima (Cursor / Claude plugin aws-core)

El plugin **aws-core** del Agent Toolkit incluye MCP. A mano, equivalente:

```json
{
  "mcpServers": {
    "aws-mcp": {
      "type": "stdio",
      "command": "uvx",
      "args": [
        "mcp-proxy-for-aws-cli@latest",
        "https://aws-mcp.us-east-1.api.aws/mcp",
        "--metadata",
        "AWS_REGION=us-east-1"
      ]
    }
  }
}
```

Ajustá `AWS_REGION` a tu región por defecto. En entornos con auth gestionada por el proxy, seguí la guía del plugin (p. ej. `--skip-auth` solo donde el toolkit lo documente para tu instalación).

## CLI global

```bash
aws configure agent-toolkit
```

Asistente interactivo: enlaza MCP y skills según la guía oficial.

## `retrieve_skill` vs archivos locales

| Modo | Cuándo |
|------|--------|
| Local `~/.claude/skills/<name>/` | Encargo, offline, mismas versiones que instalaste con `sync-aws-agent-toolkit.sh` |
| MCP `retrieve_skill` | Skill no instalada, o necesitás `references/` / `scripts/` sin copia local |

Parámetro típico: `file="references/ejemplo.md"` relativo a la skill.

**Prohibido:** usar MCP para leer secretos del usuario o escribir datos de negocio; solo artefactos empaquetados de la skill.

## Búsqueda de skills en runtime

Sin instalar localmente, el agente puede pedir al MCP skills relacionadas con un dominio (p. ej. databases, ECS). Si el resultado es estable, instalá esa skill con el script de sync para Encargo/Ollama.