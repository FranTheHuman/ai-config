# Upstream: terraform-skill (Anton Babenko)

- Repositorio: [github.com/antonbabenko/terraform-skill](https://github.com/antonbabenko/terraform-skill)
- Marketplace: [agenticskills.io/skills/terraform-skill](https://agenticskills.io/skills/terraform-skill)
- Licencia: Apache-2.0

## Rutas en esta máquina

| Ubicación |
|-----------|
| `~/.claude/skills/terraform-skill/` |
| `~/.agents/skills/terraform-skill/` |
| Canon en Claude Config: `skills/terraform-expert/` (router) + upstream instalado por script |

## Sincronizar / actualizar

```bash
bash "$HOME/Desktop/ME/Claude Config/scripts/sync-terraform-skill.sh"
```

Equivale a:

```bash
npx skills add antonbabenko/terraform-skill -g -a claude-code cursor -s terraform-skill -y --copy
rsync -a "$HOME/Desktop/ME/Claude Config/skills/terraform-expert/" \
  ~/.claude/skills/terraform-expert/
rsync -a "$HOME/Desktop/ME/Claude Config/skills/terraform-expert/" \
  ~/.agents/skills/terraform-expert/
```

Tras instalar, leé `SKILL.md` del upstream para `metadata.version`.

## Referencias (progressive disclosure)

Cargar bajo demanda desde `terraform-skill/references/`:

| Archivo | Contenido |
|---------|-----------|
| `code-patterns.md` | count/for_each, moved, versiones, write_only, provisioners |
| `state-management.md` | backends, locks, migración, destroy seguro |
| `module-patterns.md` | layout, contratos var/output |
| `ci-cd-workflows.md` | GH Actions, GitLab, Atlantis |
| `security-compliance.md` | trivy, checkov, secretos |
| `testing-frameworks.md` | terraform test, Terratest, mocks |
| `code-intelligence-lsp.md` | terraform-ls, degradation gate |
| `quick-reference.md` | cheat sheets, OpenTofu vs TF |

## MCP opcional

El repo publica `mcp.json` para integración Terraform MCP (esquemas/docs). Cursor: plugin marketplace `antonbabenko/agent-plugins` si querés MCP + code-intelligence; no es obligatorio para la skill local.

## Verificación rápida

```bash
test -f ~/.claude/skills/terraform-skill/SKILL.md && echo OK upstream
terraform version 2>/dev/null || tofu version
```