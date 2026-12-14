---
description: Credenciales, Agent Toolkit y MCP
agent: aws-architect-master
subtask: true
---

You are running the OpenCode command /aws-setup.
Use agent context for `aws-architect-master` when relevant.
Arguments from the user (if any): $ARGUMENTS

# /aws:setup — Credenciales, Agent Toolkit y MCP

Configura el entorno local para que un agente trabaje con AWS usando el [Agent Toolkit for AWS](https://github.com/aws/agent-toolkit-for-aws): CLI, login, skills globales y MCP.

## Instructions

1. Leé skill `aws-agent-toolkit` (load via skill tool) §2–4 y `reference-mcp.md`.
2. Verificá: `uvx --version`, `aws --version` (o guía instalación CLI v2).
3. Pedí **en un solo mensaje**: nombre de perfil AWS, región por defecto, y si la cuenta es experiencia nueva (proyecto) o avanzada.
4. Autenticación solo vía `aws login` o `aws signup` — **nunca** access keys en chat.
5. Ejecutá `aws sts get-caller-identity` con el perfil acordado.
6. Instalá/actualizá skills oficiales:

   ```bash
   bash "$HOME/Desktop/ME/Claude Config/scripts/sync-aws-agent-toolkit.sh"
   ```

7. Opcional CLI: `aws configure agent-toolkit` (wizard interactivo; el usuario completa pasos en terminal).
8. Cursor: indicá importar marketplace `aws/agent-toolkit-for-aws` e instalar plugin **aws-core** si aún no está.

## Output format

- Resumen: perfil, región, cuenta (ARN de `get-caller-identity`)
- Rutas: `~/.claude/skills/`, `~/.agents/skills/`, estado MCP
- Próximo paso: `/aws:implement` o skill hija según `reference-routing.md`
