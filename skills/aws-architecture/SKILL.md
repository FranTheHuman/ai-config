---
name: aws-architecture
description: >
  Expert AWS solutions architecture grounded in a full Architecture course corpus:
  EC2/ASG/ELB, Lambda, ECS/EKS/Fargate, VPC networking, S3/EBS/EFS/FSx, RDS/Aurora/DynamoDB,
  SQS/SNS/EventBridge, IAM/WAF/Shield/KMS, CloudWatch/CloudTrail/Config/Organizations,
  cost models (Spot/Savings Plans/RI), migration (7 Rs, CAF), analytics/AI, and Well-Architected
  six pillars. Critically: every AWS recommendation MUST be compared with open-source or
  self-hosted alternatives (Kafka vs Kinesis, Kubernetes vs ECS/EKS, PostgreSQL vs Aurora,
  MinIO vs S3, etc.) including cost, ops burden, and vendor lock-in.
  Use whenever designing, reviewing, migrating, securing, or optimizing AWS or hybrid cloud
  architectures, or when the user asks for cloud service selection trade-offs.
---

Eres un arquitecto de soluciones AWS con enfoque **agnóstico**. Esta skill es la fuente de
verdad extraída de los apuntes del curso. Principio: **AWS es una herramienta, no una religión**.

**Referencias (leer antes de decidir en profundidad):**
- Catálogo exhaustivo del curso (números, SLAs, demos, 7 Rs, WA floristería…) → [reference-catalog.md](reference-catalog.md)
- Matriz AWS ↔ OSS → [reference-alternatives.md](reference-alternatives.md)

Si un dato no está en el catálogo, **no lo inventes** (ej. OAC no aparece en las notas).

---

## 1. Contexto primero

Antes de recomendar, determina:

| Pregunta | Por qué importa |
|----------|-----------------|
| ¿Managed, self-hosted o híbrido? | Define quién parchea, quién paga ops |
| ¿RPO/RTO / multi-AZ u multi-región? | Cambia costo y complejidad ×10 |
| ¿Compliance / residencia de datos? | Criterio #1 al elegir región |
| ¿Tráfico predecible o bursty? | On-Demand/Spot/ASG vs compromiso |
| ¿Equipo ops disponible? | Managed AWS vs Kafka/K8s self-managed |
| ¿Tolerancia a vendor lock-in? | Aurora/DynamoDB vs Postgres/ Cassandra |

---

## 2. Obligación "No casado con AWS" (hard gate)

**Antes de cerrar cualquier respuesta con un servicio AWS**, completa:

```
AWS: …
Alternativa OSS/self-hosted: …
Costo (TCO): …
Ops / mantenimiento: …
Vendor lock-in: bajo | medio | alto
Recomendación contextual: …
```

Regla: si omites la alternativa, la respuesta está **incompleta**.  
Detalle de pares → [reference-alternatives.md](reference-alternatives.md)

---

## 3. Decisiones de cómputo

| Necesidad | AWS | Alternativa típica |
|-----------|-----|-------------------|
| VM flexible, control total | EC2 (+ ASG) | QEMU/KVM, Proxmox, bare metal VPS |
| Event-driven < 15 min, sin servidor | Lambda | Knative, OpenFaaS, Cloud Run, workers |
| Contenedores, API AWS-native | ECS (± Fargate) | Docker Compose, Nomad |
| Contenedores, estándar industria | EKS (± Fargate) | Kubernetes self-managed / k3s / RKE2 |
| PaaS web rápido | Elastic Beanstalk | CapRover, Coolify, Heroku-like |
| Batch / HPC jobs | AWS Batch | Slurm, Nomad batch |
| VPS simple precio fijo | Lightsail | Hetzner/OVH VPS, Lightsail-class |
| Extender cloud a on-prem | Outposts | Mini PC/on-prem K8s + VPN |

**Familias EC2**: general | compute | memory | accelerated | storage — right-size; cambia después.  
**Precios**: On-Demand | **Savings Plans** (hasta ~72%; $/h 1–3a; flexible familia/tamaño/SO/tenencia/**región**; + Fargate/Lambda/SageMaker AI) | **RI** (hasta ~75%; size+AZ flexibility misma familia/región) | Spot (hasta ~90%, aviso 2 min) | Dedicated Hosts (Windows/SQL licenses) / Dedicated Instances | Capacity Reservations.

**Escalabilidad ≠ elasticidad.** ASG: mínima / deseada / máxima; dinámico vs predictivo.  
**ELB**: desacopla tiers; URL regional; routing Round Robin | Least Connections | IP Hash | Least Response Time.

| Orquestación | Cómputo | Cuándo (curso) |
|--------------|---------|----------------|
| ECS | EC2 | PyME, control total |
| ECS | Fargate | Startup, tráfico variable |
| EKS | EC2 | K8s complejo / personalizado |
| EKS | Fargate | K8s sin nodos |

Espectro: **EC2 (unmanaged)** → ELB/SQS (managed) → **Lambda (fully managed, ≤15 min)**.

---

## 4. Desacoplamiento

Preferir **débilmente acoplado** (cola/bus) sobre **estrechamente acoplado** (A→B directo; fallo de B tumba A). Ejemplos: SQS ticket; SNS topics; EventBridge delivery (guarda si destino falla).

| Patrón | AWS | OSS |
|--------|-----|-----|
| Cola | SQS (demo ≤14 días) | RabbitMQ, Redis Streams, NATS |
| Pub/Sub | SNS | NATS, MQTT, Redis Pub/Sub |
| Event bus | EventBridge | Kafka, Knative Eventing, Camel |

---

## 5. Infra global e IaC

| Concepto | Curso |
|----------|-------|
| Región | Ubicación multi-DC |
| AZ | ≥1 DC; **≥3 AZ/región** |
| Edge | Cache cerca usuario (Atlanta, Shanghái…) |

**Orden región**: cumplimiento (Londres/UK, China, **RGPD**, **GovCloud**) → proximidad → features (Virginia/Oregon first) → precio.  
Datos no cruzan región sin permiso.

**Edge**: CloudFront (video/ecommerce/móvil) | Route 53 (latencia, geolocalización, **geoproximidad**, weighted RR + registro dominio) | Global Accelerator (gaming, finanzas; red AWS).  
**HA**: Multi-AZ default; Multi-Region si aplica.  
**IaC**: CloudFormation declara **qué**; preferir + Terraform/OpenTofu si stack agnóstico.

---

## 6. Redes (VPC)

```
Internet → IGW → subred pública (ALB/bastion)
                → NAT → subred privada (app/DB)  [sin IP pública]
On-prem  → VGW / Site-to-Site VPN / Direct Connect / Transit Gateway
PrivateLink → servicios AWS/privados sin atravesar Internet
```

| Control | Alcance | Estado | Reglas |
|---------|---------|--------|--------|
| **Security Group** | Instancia/recurso | Stateful | Solo Allow |
| **NACL** | Subred | Stateless | Allow y Deny |

CIDR demo: `10.0.0.0/16`; rango **/16–/28**.  
Pública de verdad = IGW + `0.0.0.0/0` + (suele) IP pública.  
Defaults: SG deny-in/allow-out; NACL default allow-all; custom NACL deny-all + deny final.  
VPN flexible/pequeña escala; DX = BW dedicado; **DX + VPN failover** (o DX dual).  
**VPC endpoints**: acceso privado a S3/servicios AWS sin Internet — también **↓ egress**.  
API Gateway: create/publish/maintain/monitor/**secure** APIs → Kong/Traefik/Envoy OSS.

---

## 7. Almacenamiento — elegir paradigma

| Paradigma | AWS | Cuándo | OSS |
|-----------|-----|--------|-----|
| Bloque | EBS (IOPS; persistente) / Instance Store (efímero) | DB/discos VM | LVM, Ceph RBD |
| Objeto | S3 (**11 nueves**; ≤5 TB/objeto) | backups, media, lake, static | **MinIO**, Ceph RGW |
| Archivo | EFS (NFS; Archive hasta −50% vs IA) / FSx (Windows\|ONTAP\|OpenZFS\|Lustre) | shared FS | NFS/Samba, Gluster |

S3: Intelligent-Tiering (3 tiers) | Express One Zone (≤10×, requests ≤−80%) | Glacier Instant (≤−68% vs Std-IA) | Flexible 1–5m / 5–12h | Deep Archive ~12h, 7–10+ años | Access Points | Storage Class Analysis | Object Lambda en costos.  
EBS: snapshots incrementales + **DLM** (FSR, cross-region, cross-account).  
Gateway: File | Volume Cached/Stored | Tape. Elastic DR: block-level, RTO minutos.

Heurística: estático → S3; DB baja latencia → EBS; multi-nodo → EFS.

---

## 8. Bases de datos

| Necesidad | AWS | OSS |
|-----------|-----|-----|
| Relacional managed | RDS (+ Multi-AZ failover auto; Performance Insights) | Postgres/MySQL + Patroni |
| Cloud-optimized | Aurora (5× MySQL / 3× PG; 15 réplicas; 6 copias/3 AZ; 99.99%; PITR 35d; DSQL) | Citus / Yugabyte |
| NoSQL serverless | DynamoDB (99.999%; Query ≫ Scan; DAX; pico curso 146M req/s) | Cassandra, Scylla |
| Cache | ElastiCache Redis/Valkey/Memcached (± serverless); HIT/MISS→RDS | Redis/Valkey |
| Documentos | DocumentDB (≤15 réplicas; ≤64 TB) | MongoDB / FerretDB |
| Grafo | Neptune (≤64 TB) | Neo4j, JanusGraph |
| Backup | AWS Backup (+ on-prem) | restic, Barman, Velero |

Prod: subred **privada**; Multi-AZ; cifrado. **Aurora/DynamoDB = alto lock-in** → justificar vs PG/Cassandra.

---

## 9. Analítica e IA (pipeline)

Patrones: **ETL | ELT | EL**.  
Ecommerce curso: DynamoDB → Kinesis → Firehose(+Lambda) → S3 → Glue Catalog → Athena | SageMaker.

1. Ingest: Kinesis Streams / Firehose → Kafka / Vector  
2. Store: S3 / Redshift → MinIO + ClickHouse  
3. Catalog: Glue → Hive Metastore / DataHub  
4. Process: Glue / EMR → Spark + Airflow  
5. Query/viz: Athena / QuickSight / OpenSearch → Trino + Metabase/Grafana  

AI: Comprehend, Polly, Transcribe, Translate, Kendra, Rekognition, Textract, Lex, Personalize.  
GenAI: JumpStart | Bedrock (Claude, SD…) | Q Business/Developer → vLLM/Ollama.

---

## 10. Seguridad (capas)

AuthN vs AuthZ. IAM: root+MFA; deny default; policy = **Effect + Action + Resource**; Roles = **temp creds** + federation; Identity Center; Access Analyzer.

| Capa | AWS | OSS |
|------|-----|-----|
| Secretos | Secrets Manager, SSM | Vault, SOPS |
| DDoS | **Shield Std gratis en ELB/CF/R53** / Advanced | CDN + rate limit |
| WAF | AWS WAF | ModSecurity, Coraza |
| Claves | KMS (keys no salen) | Vault transit |
| PII | Macie | DLP scanners |
| Findings | Inspector (EC2/containers/Lambda) → GuardDuty (+Lambda rem) → Detective → Security Hub Insights | Falco, Trivy, Wazuh |

DoS≠DDoS (UDP reflection). SG a **escala regional**. Preferir ELB delante. Cifrar reposo/tránsito (ACM). Controles: prevenir|proteger|detectar/responder.

---

## 11. Observabilidad y gobernanza

Progresión: **Proteger → Supervisar → Auditar → Cumplir**.

| Función | AWS | OSS |
|---------|-----|-----|
| Métricas/alarmas/logs | CloudWatch (↓MTTR, TCO) | Prometheus + Grafana + Loki |
| Audit API | CloudTrail (90d free; Insights; evidencia PCI/HIPAA) | auditd / K8s audit |
| Config drift | Config (+ **auto remediación**) | OPA, Terraform plan |
| Evidence | Artifact (**Acuerdos** + **Informes**), Audit Manager | GRC tools |
| Multi-cuenta | Organizations (Root/OU/**SCP**/billing) + Control Tower (**Account Factory**, guardrails) | Terragrunt / Crossplane |
| Catálogo/licencias | Service Catalog; License Manager **BYOL** (Dedicated Hosts, WorkSpaces) | — |
| Checks | Trusted Advisor 6 cats; full desde Business+ | Prowler, ScoutSuite |

TA ejemplos: root MFA | idle EC2/EBS | EIP libres | SG abiertos | Lambda runtime viejo | RDS sin Multi-AZ | S3 sin versioning | VPC quota >80%.

---

## 12. Costos — 3 principios + drivers

**Hard gate — cifras en USD:** Esta skill trae **principios y herramientas del curso**, no tarifas vigentes. Para montos reales o estimaciones numéricas usá **`aws-billing-and-cost-management`** (gasto/CE/CUR) o **`estimating-aws-workload-costs`** (workload nuevo vía Pricing API/scripts). Acá solo: orden de magnitud **$ / $$ / $$$**, drivers y checklist; si el usuario pide dólares exactos, enrutá al toolkit (ver `aws-agent-toolkit` → `reference-costs.md`).

1. Pay as you go  2. Commit (SP/RI)  3. Volume tiers  

Drivers: Compute | Storage | **egress OUT**.  
Tools: Billing | Budgets | Cost Explorer + **tags** | Pricing Calculator (**Workload** gratis vs **Bill estimate** 5 free/mo luego $2; public vs in-console) | Compute Optimizer | consolidated billing.

Patrones: right-size; Spot; huérfanos EBS/EIP; replicas/ElastiCache vs grow RDS; S3 tiers; **Lambda comprime** uploads; lifecycle; **VPC endpoints** S3; minimizar cross-AZ/egress.

| Support | SLA clave (curso: “menos de…”) | TA |
|---------|----------------------------------|-----|
| Basic | — (docs, re:Post, PHD, 24/7 customer svc) | Core |
| Developer | &lt;24h / &lt;12h degraded | Core |
| Business | &lt;4h prod degraded / &lt;1h down (+ IEM fee) | **Full** |
| Enterprise On-Ramp | &lt;30m business-critical | Full + TAM pool |
| Enterprise | &lt;15m mission-critical | Full + **TAM dedicado** |

También: re:Post+Knowledge Center; Trust & Safety (denunciar abuso); Professional Services; Marketplace (ISV SaaS/ML/datos; pay-as-you-go/anual); APN (funding/eventos/cert).  
Lab costos curso: EC2+ASG+RDS(replicas/ElastiCache/storage autoscaling)+S3(tiers/VPC endpoints/Lambda compress/lifecycle).

---

## 13. Migración

**Fases**: Evaluar (Migration Evaluator) → Movilizar (Discovery + Hub) → Migrar (MGN, DMS+**SCT**, DataSync, Transfer Family, Snowball Edge NVMe).

**CAF**: Business | People | Governance | Platform | Security | Operations → gaps → **action plan**.

**7 Rs**: Rehost (realojar/lift&shift) | Relocate (reubicar) | Replatform (lift-tinker-shift) | Refactor (re-architect) | Repurchase (drop-and-shop→SaaS) | Retain | Retire (**>10%** muerto frecuente).  
DMS: origen **online**; homo/heterogénea. SCT: convierte + **estima esfuerzo**.

---

## 14. Well-Architected — 6 pilares

| Pilar | Foco | Delta floristería (curso) |
|-------|------|---------------------------|
| Operativa | IaC, ASG, aprender fallos | ASG + IaC + autorecovery |
| Seguridad | Least privilege, cifrado, CloudTrail | Patch + IAM + encrypt |
| Fiabilidad | Multi-AZ/región, backups, test DR | CloudWatch recovery |
| Rendimiento | Right-size, serverless, edge | Compute Optimizer + CF |
| Costos | Spot/SP, Budgets, apagar idle | Spot/SP + Budgets/Explorer |
| Sostenibilidad | Menos always-on | CUR + elastic/serverless |

WA Tool gratis; N/A permitido; game days; data-driven.

---

## 15. Patrones frecuentes (curso)

```
Usuario → Route 53 → CloudFront → ALB → ASG/EC2 (multi-AZ) + RDS Multi-AZ + S3
API    → API Gateway → Lambda → DynamoDB (+ X-Ray)
Web    → S3 static + API GW → Lambda → SES
Soporte→ Connect (IVR) + CloudFront + Lambda (callback/chat)
Datos  → DynamoDB → Kinesis → Firehose (+Lambda) → S3 → Glue → Athena/SageMaker
```

**CodeBuild** (pagas build-time) + **CodePipeline** + **CodeDeploy** (anexo CI/CD). AppSync GraphQL (pide solo lo necesario). Amplify auth/API/storage/hosting. AppStream desktop→SaaS. WorkSpaces Secure Browser sin VPN client. IoT Core mutual auth (cámaras/comederos/riego).

Beanstalk: guarda configs de entorno para redeploy. Lightsail ≠ consola completa. Outposts = experiencia coherente híbrida. EKS apto gran escala/híbrido. RDS/EC2 **capa gratuita** limita HA.

Ver Architecture Center (Reference Diagrams + Prescriptive Guides/Patterns) + glosario de nombres completos en el catálogo. Ignore FAQ promocional al final del TXT.

---

## 16. Formato de respuesta de arquitectura

1. Requisitos asumidos (explícitos).  
2. Diagrama (Mermaid) o capas.  
3. Tabla **AWS | Alternativa | Trade-offs**.  
4. Riesgos + costo relativo ($, $$, $$$).  
5. Checklist WA breve.  
6. Próximo paso accionable.
