# /terraform:module — Crear o endurecer un módulo reusable

Estructura, contratos y tests alineados con module-patterns del upstream.

## Instructions

1. Leé `terraform-skill/references/module-patterns.md` completo antes de escribir archivos.
2. Generá: `main.tf`, `variables.tf`, `outputs.tf`, `versions.tf`, `README.md`, `examples/minimal/`.
3. Variables: `description` + `type` + `validation` donde aplique; `sensitive` para secretos.
4. Outputs: estables, no exportar objetos provider enteros salvo necesidad.
5. Si TF ≥1.6: stub `tests/module_test.tftest.hcl` con `command = plan` mínimo.
6. Validar: `terraform fmt`, `validate` en `examples/minimal`.

## Output format

Árbol de archivos, snippets clave, comandos de validación, Response Contract.