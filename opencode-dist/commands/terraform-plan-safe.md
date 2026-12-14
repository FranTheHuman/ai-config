# /terraform:plan-safe — Plan y apply con controles

Guía un cambio con plan artefactado, sin apply ciego ni destroy accidentales.

## Instructions

1. Confirmá contexto: directorio raíz del módulo, workspace, backend, cuenta/región, criticidad.
2. `terraform init` (o `tofu init`) si hace falta; nunca asumas init previo.
3. `terraform plan -out=plan.tfplan` (ajustar var-files); guardar/evidenciar salida.
4. Si hay destroy o replace: resaltar cada recurso; si el usuario no pidió destroy, detenete.
5. Para prod: solo `apply plan.tfplan` tras revisión; prohibido `-auto-approve` en prod/destroy.
6. Rollback documentado si el plan muta state de forma irreversible.

## Output format

Supuestos, resumen del plan (add/change/destroy), riesgos, comandos exactos, rollback, Response Contract.