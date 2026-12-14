# Elegir motor IaC (AITAX / Peperina)

## Estado actual (referencia)

`aitax-infra` lleva **CloudFormation** en `infra/cfn/` (network, EKS, ECR, KMS, IRSA). **Kubernetes** en `k8s/`.

## Cuándo Terraform/OpenTofu

- Nuevo componente con ciclo de vida propio y state separado (`prod/networking/`, `prod/eks/`).
- Módulos compartidos entre cuentas/regiones o proveedor adicional (azurerm, google).
- Tests `terraform test` / Terratest en CI del repo.
- Migración gradual desde CFN con `import` / `moved` y planes 0 destroy.

## Cuándo mantener CFN

- Cambios acotados a templates ya desplegados y documentados (`deploy-env.sh`).
- Equipo sin pipeline TF aún; riesgo de doble fuente de verdad.

## Regla práctica

**Un recurso → un motor.** No mezclar CFN y TF gestionando el mismo logical ID sin `import` explícito y documentación de ownership.

Migración CFN→TF (alto nivel):

1. Inventario de stacks y dependencias.
2. State nuevo por componente; `terraform import` o bloques `import` (≥1.5).
3. `plan` sin destroy en prod; validar en staging.
4. Retirar stack CFN solo tras tráfico estable y backup de state.

Para diseño AWS agnóstico (OSS, costos cualitativos): `aws-architecture`. Para procedimientos AWS API: `aws-agent-toolkit`.