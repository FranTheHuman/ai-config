# Matriz AWS ↔ Open Source / Self-hosted / Multi-cloud

**Uso obligatorio:** por cada servicio AWS recomendado, citar al menos una fila de esta matriz (o equivalente razonable) y evaluar trade-offs.

Leyenda trade-off típica (ajustar al contexto del usuario):

| Dimensión | Qué mirar |
|-----------|-----------|
| Costo $ | Factura cloud vs VPS/hardware + gente |
| Ops | Parches, upgrades, on-call, backups |
| Lock-in | Effort de salir del servicio |
| HA | Multi-AZ “baterías incluidas” vs montarlo tú |

---

## Compute y orquestación

| AWS | Alternativas | Cuándo preferir AWS | Cuándo preferir OSS/self-hosted |
|-----|--------------|---------------------|----------------------------------|
| **EC2** | Proxmox, KVM/libvirt, VPS (Hetzner, OVH), bare metal | Burst global, compliance AWS, integración IAM/VPC | Carga estable 24/7; presupuesto fijo; control HW |
| **ASG + ELB** | HAProxy/Nginx + Keepalived; Traefik; MetalLB + HPA | Escala elástica multi-AZ nativa | Cluster pequeño conocido; costo ASG+LB alto |
| **Lambda** | OpenFaaS, Knative, Cloud Functions/Run, temporal workers | Spikes impredecibles; ops mínima; <15 min | Cold start inaceptable; workloads largos; costo alto a alto RPS sostenido |
| **ECS** | Docker Compose, Nomad | Equipo AWS-centric; Fargate | Portabilidad; evitar API AWS |
| **EKS** | kubeadm, k3s, RKE2, OpenShift, GKE/AKS | Control Plane managed + AWS integrations | Costo EKS; cluster on-prem/borde; evitar lock CNI/LB AWS |
| **Fargate** | Cloud Run, Nomad+raw, K8s serverless (KNative) | Sin nodos | Necesitas GPU/custom kernel/ DaemonSets |
| **ECR** | Harbor, ghcr.io, GitLab Registry, Quay | Misma cuenta IAM | Multi-cloud; escaneo policy propia |
| **Batch** | Slurm, Volcano, Nomad batch | Escala efímera en Spot | HPC on-prem ya con Slurm |
| **Beanstalk** | Coolify, CapRover, Dokku, Heroku | Demo rápida en AWS | PaaS portable |
| **Lightsail** | VPS commodity | Familiaridad AWS | Mejor precio/perf en otros proveedores |
| **Outposts** | Stack on-prem (K8s + MinIO + PG) | Residencia + APIs AWS idénticas | Evitar hardware AWS caro |

---

## Mensajería y eventos

| AWS | Alternativas | Notas trade-off |
|-----|--------------|-----------------|
| **SQS** | RabbitMQ, Redis Streams, NATS JetStream, ActiveMQ | SQS: cero ops, at-least-once; OSS: ordering/routing avanzado, costo fijo |
| **SNS** | NATS, Mosquitto/MQTT, Redis Pub/Sub, Courier | SNS: fan-out managed a email/SMS; OSS: sin SMS nativo |
| **EventBridge** | Apache Kafka + schema registry, Knative Eventing, Camel | EventBridge: SaaS connectors; Kafka: throughput y ecosistema |

**Regla pragmática:** alto volumen sostenido / multi-datacenter → **Kafka/Redpanda**; colas simples entre 2 servicios → SQS o RabbitMQ.

---

## Redes, DNS, edge, API

| AWS | Alternativas |
|-----|--------------|
| **VPC / SG / NACL / IGW / NAT / VGW** | nftables, Calico/Cilium, PF |
| **VPC endpoints** (privado a S3/servicios; ↓ egress) | Private networking + proxy; internal DNS |
| **Client VPN** (remotos, OpenVPN managed) | WireGuard, OpenVPN self-host, Tailscale/Headscale |
| **Site-to-Site VPN** (sucursal/DC↔VPC) | strongSwan/IPsec, WireGuard site-to-site |
| **Direct Connect** (fibra dedicada, migrate masiva, video) | Cross-connect colo, MPLS, IPsec sobre Internet |
| **DX + VPN failover** (patrón curso) | Dual circuits + IPsec backup |
| **PrivateLink** | Internal LB + mesh (Istio/Linkerd); PSC (GCP) |
| **Transit Gateway** | FRR/OSPF, WireGuard hub-spoke |
| **API Gateway** (secure APIs any scale) | Kong, Traefik, Envoy Gateway, APISIX, Nginx |
| **Route 53** (latencia/geo/geoproximidad/weighted + domreg) | PowerDNS, Bind, Cloudflare DNS, Knot |
| **CloudFront** (video/ecommerce/móvil) | Cloudflare, Fastly, Bunny, Varnish |
| **Global Accelerator** (gaming/finance) | Anycast CDN/DNS, BGP propio |

**Costo:** NAT Gateway y egress suelen sorprender — comparar VPS + Cloudflare.  
**Curso:** VPN = flexible/pequeña escala (comparte BW Internet); DX = BW dedicado/compliance; combo frecuente VPN failover de DX o DX dual para agregar BW.

---

## Almacenamiento

| AWS | Alternativas | Lock-in |
|-----|--------------|---------|
| **S3** | **MinIO**, Ceph RGW, Garage, SeaweedFS, Wasabi/Backblaze B2 | API S3 es de-facto estándar → lock-in bajo si evitas features exclusivas |
| **EBS** | Discos cloud provider, LVM, Ceph RBD | Snapshots/API AWS = medio |
| **Instance Store** | NVMe local bare metal | — |
| **EFS** | NFS server HA, Gluster, CephFS, JuiceFS+S3/MinIO | Protocolo NFS portable |
| **FSx Lustre/Windows/…** | Lustre on-prem, Samba AD, NetApp ONTAP propio | Alto si usas features FSx |
| **Storage Gateway** | rclone mount, MinIO gateway patterns, NFS→S3 sync jobs | — |
| **Elastic DR** | DRBD, Proxmox replication, Veeam, ZFS send | — |

**Heurística:** API S3-compatible (MinIO) maximiza portabilidad; Glacier-class barato a cambio de tiempos de restore — en OSS usa cold HDD + políticas.

---

## Bases de datos y cache

| AWS | Alternativas | Lock-in |
|-----|--------------|---------|
| **RDS MySQL/PG** | PostgreSQL/MySQL + Patroni, CloudNativePG, Vitess | Bajo si evitas extensiones propietarias |
| **Aurora** | PG + Citus, YugabyteDB, CockroachDB, Neon | **Alto** (wire-compatible ≠ storage-compatible) |
| **DynamoDB** | Cassandra, ScyllaDB, FoundationDB, MongoDB, KeyDB patterns | **Alto** (modelo acceso/particiones) |
| **DAX** | Sidecar Redis cache delante del store | — |
| **ElastiCache Redis** | Redis/Valkey self-hosted, KeyDB, Dragonfly | Bajo |
| **DocumentDB** | MongoDB Community, FerretDB (PG) | Medio (compatibilidad “Mongo” limitada a veces) |
| **Neptune** | Neo4j, JanusGraph, Memgraph | Alto en Gremlin/SPARQL managed quirks |
| **Redshift** | ClickHouse, DuckDB, Trino+Parquet, Snowflake/BigQuery | Alto |
| **AWS Backup** | restic, Borg, Barman, Velero, pgBackRest | — |

**Advertencia Aurora/DynamoDB:** excelentes managed, pero son el mayor vector de lock-in del data plane — exigir justificación explícita vs Postgres/Cassandra.

---

## Data / streaming / analytics

| AWS | Alternativas |
|-----|--------------|
| **Kinesis Data Streams** | **Apache Kafka**, Redpanda, Pulsar |
| **Data Firehose** | Vector, Fluent Bit, Kafka Connect sinks |
| **Glue ETL** | Spark + Airflow/Dagster/Prefect, dbt |
| **Glue Data Catalog** | Hive Metastore, DataHub, OpenMetadata |
| **EMR** | Self-managed Spark/Hadoop, Databricks, Spark on K8s |
| **Athena** | Trino/Presto, DuckDB, Spark SQL sobre Parquet |
| **QuickSight** | Metabase, Grafana, Superset, Redash |
| **OpenSearch Service** | OpenSearch/Elastic self-hosted |

---

## AI / ML

| AWS | Alternativas |
|-----|--------------|
| **Bedrock** | vLLM, Ollama, TGI, APIs Anthropic/OpenAI directas, LiteLLM proxy |
| **SageMaker** | MLflow + K8s, Kubeflow, Ray Train |
| **Rekognition / Textract / …** | OpenCV, Whisper, Tesseract, EasyOCR, spaCy, HuggingFace models |
| **Kendra** | OpenSearch + NLP, Typesense, Meilisearch, Qdrant+embeddings |
| **Q Developer** | Copilot OSS stacks, Continue.dev, Cody self-hosted models |

**Trade-off GenAI:** Bedrock = compliance + multi-model API; self-host = costo GPU fijo + ops, datos 100% en tu perímetro.

---

## Seguridad e identidad

| AWS | Alternativas |
|-----|--------------|
| **IAM / Identity Center** | Keycloak, Authentik, FreeIPA, Dex + OIDC |
| **Secrets Manager / SSM** | HashiCorp Vault, SOPS+age, Infisical, Doppler |
| **KMS** | Vault Transit, cloud HSM, age, Mozilla SOP |
| **ACM** | cert-manager + Let's Encrypt, step-ca (ACM también protege on-prem conectado, según curso) |
| **WAF** | ModSecurity, Coraza, CrowdSec, Cloudflare WAF |
| **Shield** | Proveedor CDN/DDoS (Cloudflare Magie/etc.), Fail2ban (L7 parcial) |
| **GuardDuty / Inspector** | Falco, Trivy, Wazuh, OSSEC, Suricata |
| **Security Hub** | DefectDojo, custom dashboards SIEM (ELK) |
| **Macie** | Open-source DLP / regex classifiers / Nightfall-like tools |

---

## Observabilidad y gobernanza

| AWS | Alternativas |
|-----|--------------|
| **CloudWatch** | Prometheus + Grafana + Loki + Tempo/Jaeger |
| **CloudTrail** | Kubernetes audit logs, auditd, Cloud provider audit, Vector→SIEM |
| **X-Ray** | OpenTelemetry + Jaeger/Zipkin/Tempo |
| **Config** | OPA/Gatekeeper, Terraform Cloud/Atlantis policies, Ansible |
| **Organizations / SCP / Control Tower** | Terragrunt hierarchy, Crossplane compositions, GitOps policies |
| **Trusted Advisor / WA Tool** | ScoutSuite, Prowler (audita AWS), checklists WA manuales |
| **CodePipeline / CodeBuild** | GitHub Actions, GitLab CI, Jenkins, Tekton |
| **Amplify / AppSync** | Next.js self-host, Hasura, Apollo GraphQL Server |

---

## Migración y transferencia

| AWS | Alternativas |
|-----|--------------|
| **DMS** | Debezium, pg_dump/restore, mydumper, Airbyte |
| **SCT** | Manual SQL rewrite, Ora2Pg |
| **DataSync / Transfer Family** | rsync, rclone, lftp, Syncthing |
| **Snow Family** | Envío físico HDD/SSD cifrado, AWS no requerido |
| **App Migration Service** | Veeam, Zerto, virt-v2v, relocating VMs |

---

## Plantilla de decisión rápida

```text
1. ¿El beneficio managed justifica el premium y el lock-in?
2. ¿El equipo puede operar la alternativa OSS al SLA pedido?
3. ¿Hay API estándar (S3, PG wire, Kafka protocol) que preserve salida?
4. ¿El costo a 12–36 meses (bill + salarios + incidentes) favorece A o B?
5. Elegir A, documentar criterio de review en 6–12 meses.
```

### Ejemplos de recomendaciones contextuales

| Contexto | Preferir |
|----------|----------|
| Startup en 1 VPS, budget bajo | Postgres + MinIO + Redis + Nginx (+ opcional Kafka no) |
| Producto SaaS multi-tenant, poco ops | AWS managed (RDS/Aurora?, S3, SQS) + alternativas documentadas |
| Event streaming alto throughput | Kafka/Redpanda (AWS MSK o self-host) > Kinesis salvo integración trivial |
| DB relacional sin features Aurora | RDS PostgreSQL o Postgres+Patroni > Aurora (menos lock-in) |
| Objetos con portabilidad | S3 o MinIO con API S3; evita features S3-only si puedes |
| Contenedores y talento K8s | EKS o k3s; ECS solo si el equipo no quiere K8s |
