# Enrutamiento rápido (core skills)

Skills **core** del plugin `aws-core` — punto de partida antes de specialized.

## Desarrollo e IaC

| Señal en el pedido | Skill |
|--------------------|-------|
| CDK TypeScript/Python, constructs, stacks | `aws-cdk` |
| AWS Blocks, infra-from-code | `aws-cdk-blocks` |
| Plantillas YAML/JSON CFN | `aws-cloudformation` |
| Pipeline CodePipeline, buildspec | `aws-deployment` |
| Migrar app web a AWS Blocks | `launch-with-aws` |
| Amplify hosting, auth cliente | `aws-amplify` |

## Cómputo y contenedores

| Señal | Skill |
|-------|-------|
| Lambda, API Gateway, Step Functions | `aws-serverless` |
| EC2, ASG, right-sizing | `aws-compute` |
| ECS, EKS, ECR, Fargate | `aws-containers` |
| Emulador local de APIs AWS | `aws-emulator` |

## Datos y mensajería

| Señal | Skill |
|-------|-------|
| Elegir motor (RDS, DDB, etc.) | `aws-database` |
| SQS, SNS, EventBridge, Kinesis | `aws-messaging-and-streaming` |
| S3, EBS, EFS | `aws-storage` |

## Seguridad, red, ops

| Señal | Skill |
|-------|-------|
| IAM policies, roles, trust | `aws-iam` |
| VPC, Route 53, CloudFront, LB | `aws-networking` |
| WAF, posture, recomendaciones seguridad | `aws-security` |
| CloudWatch, X-Ray, incidentes en cuenta | `aws-observability` / `aws-investigation` |
| Gasto en cuenta, CUR, presupuestos, ahorro | `aws-billing-and-cost-management` |
| Costo mensual de arquitectura **planeada** | `estimating-aws-workload-costs` |
| Solo comparar barato/caro vs OSS (sin USD) | `aws-architecture` + [reference-costs.md](reference-costs.md) |

## IA

| Señal | Skill |
|-------|-------|
| Bedrock, KB, AgentCore, Converse API | `amazon-bedrock` |
| SageMaker, endpoints, discovery | `aws-ai-ml` |
| Monetización de app con usuarios pagos | `aws-app-monetization` |

## Cuenta y revisión

| Señal | Skill |
|-------|-------|
| `aws login`, signup, credenciales CLI | `signing-in-to-aws` |
| Revisión Well-Architected completa | `aws-well-architected-review` |

## Specialized (ejemplos)

Cuando el core indique un runbook paso a paso o el usuario nombre un servicio concreto, buscá en [reference-skill-index.md](reference-skill-index.md):

- Aurora, Neptune, DocumentDB → `amazon-aurora-*`, `amazon-neptune`, …
- MSK, Glue, Athena → skills `managing-amazon-msk`, `querying-data-lake`, …
- EC2 launch, EFS troubleshoot → `launching-ec2-instance-with-best-practices`, `troubleshooting-efs`, …

Regla: **una skill primaria** por tarea; specialized solo como segunda lectura.