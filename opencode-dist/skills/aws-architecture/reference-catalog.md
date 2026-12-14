# Catálogo de referencia — Apuntes AWS Architecture

Fuente exclusiva: `Amazon Web Services.txt`.  
Comparar siempre con OSS → [reference-alternatives.md](reference-alternatives.md).  
**No inventar** features ausentes del TXT (p. ej. OAC no aparece en las notas).

## Glosario — nombres completos (curso)

| Abrev. | Nombre completo |
|--------|-----------------|
| EC2 | Amazon Elastic Compute Cloud |
| ELB | Elastic Load Balancing |
| AMI | Amazon Machine Image |
| VPC | Amazon Virtual Private Cloud |
| SG | Security Groups / Grupos de seguridad |
| NACL | Network ACL / ACL de red |
| IGW | Internet Gateway |
| VGW | Virtual Private Gateway |
| S3 | Amazon Simple Storage Service |
| EBS | Amazon Elastic Block Store |
| EFS | Amazon Elastic File System |
| RDS | Amazon Relational Database Service |
| SQS | Amazon Simple Queue Service |
| SNS | Amazon Simple Notification Service |
| IAM | AWS Identity and Access Management |
| ACM | AWS Certificate Manager |
| KMS | AWS Key Management Service |
| DMS | AWS Database Migration Service |
| SCT | AWS Schema Conversion Tool |
| MGN | AWS Application Migration Service |
| CAF | AWS Cloud Adoption Framework |
| WA | Well-Architected |
| ECR/ECS/EKS | Elastic Container Registry / Service / Kubernetes Service |

---

## 1. Compute

### EC2
- Multitenancy + hipervisor administrado por AWS.
- SO Linux/Windows; control total del software en la instancia.
- Escalado **vertical** (más CPU/RAM en una instancia) vs **horizontal** (más instancias).
- **Escalabilidad** = potencial de crecer; **elasticidad** = ajuste automático bajo demanda.
- Mejor práctica: instancias **redundantes en múltiples AZ** (sin SPOF).
- Cobro: solo instancias **en ejecución** (no detenidas/terminadas).
- Conexión: SSH (Linux), RDP (Windows), **Systems Manager**.
- Demo: Amazon Linux, **t2.micro** (1 vCPU / 1 GB, **capa gratuita / Free Tier**), key pair, SG HTTP, EBS **gp3** 8 GB, user data (Nginx).
- Pricing hypo: también aparece **t4g.nano** (menor precio que cubre necesidad).

### Familias de instancias
| Familia | Optimizado para |
|---------|-----------------|
| Uso general | Balance CPU/RAM/red — web, repos |
| Cómputo | CPU — juegos, HPC, ML, modelado científico |
| Memoria | RAM — datasets grandes en memoria |
| Acelerada | GPU/aceleradores — FP, gráficos, pattern matching |
| Almacenamiento | I/O local alto |

### AMI
Plantilla: SO + config almacenamiento + arquitectura + permisos de lanzamiento + software.  
Fuentes: personalizada | AMI AWS | Marketplace. Repetibilidad al escalar.

### Precios EC2 (detalle curso)
| Modelo | Highlights |
|--------|------------|
| **On-Demand** | Hora o segundo; sin compromiso; baseline / experimentar |
| **Savings Plans** | Compromiso **$/h** por **1 o 3 años**; hasta **~72%**; descuento **independiente** de familia, tamaño, SO, tenencia o **región**; aplica a **EC2 + Fargate + Lambda + SageMaker AI**; pago All / Partial / No Upfront |
| **Reserved Instances** | Hasta **~75%**; 1–3 años; All/Partial/No Upfront; AWS aplica descuento a **otros tamaños de la misma familia** y a **varias AZ de la misma región** |
| **Spot** | Hasta **~90%**; AWS puede reclamar; **aviso 2 minutos**; solo workloads tolerantes a interrupción |
| **Dedicated Hosts** | Servidor físico exclusivo; control placement; licencias **Windows / SQL Server**; compliance/regulatorio |
| **Dedicated Instances** | Aislamiento físico de otras cuentas **sin** elegir el host |
| **Capacity Reservations** | Reserva capacidad en **AZ concreta**; cobro On-Demand **usada o no**; cargas críticas |

### Auto Scaling (ASG)
- Capacidad **mínima** / **deseada** / **máxima**.
- Mínima = umbral inferior; se lanza al crear el grupo (ej. mínimo **4**).
- **Dinámico** (tiempo real) vs **predictivo** (programa según demanda prevista).
- Métricas vía **CloudWatch** (CPU, latencia, app).
- Escala cada capa de forma **independiente** (pedido vs preparación en metáfora).

### ELB
Beneficios (curso): (1) distribución eficiente (2) escalado automático (3) administración simplificada (AWS opera/parchea el LB).  
- Escala con tráfico **sin coste por hora** adicional por elasticidad.
- Tráfico **interno y externo**; **URL regional** única; desacopla frontend↔backend.
- Frontend no conoce backends; nueva instancia se registra sola en el LB.
- Puede dirigir a instancia con **menos solicitudes pendientes**.
- Routing: **Round Robin** | **Least Connections** | **IP Hash** | **Least Response Time**.
- Nota curso: puedes usar LB de terceros, pero entonces **tú** parcheas/failover/mantienes.

### Interacción con AWS
Todo es **API**. Canales:
- **Consola**: UI web; búsqueda; flujos simplificados; **aplicación móvil / app móvil** (supervisar recursos, alarmas, facturación); **varias identidades** pueden iniciar sesión a la vez.
- **CLI** (+ **AWS CloudShell**: terminal gestionada con CLI ya instalada).
- **SDK** (Python, Java, .NET, C++…).
Automatización con scripts = práctica clave de implementaciones predecibles.

### Responsabilidad compartida (cómputo)
- AWS: seguridad **de** la nube (HW, hipervisor, infra).
- Cliente en EC2 (no administrado): SO huésped, parches, apps, security groups, datos.

### Espectro managed
| Tipo | Ejemplos | Cliente hace |
|------|----------|--------------|
| No administrado | EC2 | SO, parches, red, apps |
| Administrado | ELB, SNS, SQS | Configurar; AWS opera |
| Completamente / serverless | Lambda | Código + seguridad del código |

### Lambda
- Event-driven; sin servidores visibles; escala auto; cobro hasta **milisegundo**; máx **15 minutos**.
- Runtimes: Java, Python, Node.js (+ custom runtime).
- Casos curso: (1) redes sociales — resize/filtros al subir foto (2) agregador noticias — personalización (3) juego online — eventos/estado/leaderboard; también requests web, lotes, informes.
- Demo: SQS → Lambda → CloudWatch Logs (+ permisos IAM).

### Contenedores
| Pieza | Rol |
|-------|-----|
| **ECR** | Registro OCI; push/pull CLI |
| **ECS** | Orquestación Docker AWS-native |
| **EKS** | Kubernetes administrado |
| **Fargate** | Motor **cómputo** serverless para contenedores (no es orquestador) |

| Orquestación | Cómputo | Cuándo (curso) |
|--------------|---------|----------------|
| ECS | EC2 | PyME; control total red/HW |
| ECS | Fargate | Startup; tráfico variable; foco en código |
| EKS | EC2 | Escala/complejidad K8s; personalización profunda; **híbridas / gran escala** |
| EKS | Fargate | Potencia K8s sin gestionar nodos |

ECR: registro gestionado **OCI**; push/pull CLI. Flujo: push ECR → orquestación ECS|EKS → cómputo EC2|Fargate.  
Fargate: **paga solo recursos de los contenedores**; sin flota EC2.

### Otros compute
- **Elastic Beanstalk**: subes código + config; provisiona EC2/red/scaling/LB/**health**; Java/.NET/Python/Node/Docker…; ideales: **apps web, REST APIs, backends móviles, microservicios**; visibilidad/control de recursos; **guardar configs de entorno** para redeployar igual.
- **AWS Batch**: jobs batch; programa/escala flota EC2; científica, riesgo financiero, transcoding, big data, ML training, **genómica**.
- **Lightsail**: VPS + storage + DB + red a **precio mensual predecible**; SMB, poco tráfico, blogs, labs; **experiencia simple sin la complejidad de la Consola completa**.
- **Outposts**: extiende compute/storage/red AWS al DC; **experiencia coherente** cloud↔on-prem; baja latencia, edge remoto, modernizar legacy, **residencia de datos**.

---

## 2. Desacoplamiento (mensajería)

Preferir **débilmente acoplado / loosely coupled** (microservicios + buffer: cola/bus) sobre **estrechamente/fuertemente acoplado / tightly coupled** (comunicación directa A→B; si B falla, A también falla / puede tumbar el sistema).

| Servicio | Modelo | Ejemplo / notas curso |
|----------|--------|------------------------|
| **SQS** | Cola | Agente soporte → cola → especialista; productor encola, consumidor procesa y **borra**; no pierde mensajes; escala auto; demo retención hasta **14 días**; cola estándar en demo |
| **SNS** | Pub/Sub vía topics | Notificación “pedido listo”; topics filtrados (productos/ofertas) vs un solo blast email; suscriptores: web, email, SMS, push, Lambda, endpoints |
| **EventBridge** | Event bus serverless | Delivery comida: pedido/pago → pago, restaurante, inventario, entrega (independientes); **almacena y reprocesa** si un destino falla; fuentes: apps, AWS, SaaS |

---

## 3. Infraestructura global e IaC

| Concepto | Definición |
|----------|------------|
| **Región** | Ubicación física con varios data centers |
| **AZ** | 1+ DC aislados de fallos; **≥3 AZ por región** |
| **Edge** | Caché cerca del usuario (ej. Atlanta, Shanghái) |

**Orden elegir región**: 1) **Cumplimiento/residencia** 2) Proximidad/latencia 3) Disponibilidad de features 4) Precio.  
Datos **no salen de región** sin permiso explícito.

Ejemplos cumplimiento:
- **Londres** → datos Reino Unido.
- Regiones **China** → frontera CN.
- **RGPD/GDPR** (UE): consentimiento, acceso y borrado de datos personales.
- **GovCloud**: agencias US/contratistas; controles físicos/operativos/personal estrictos.
- Features suelen debutar en **Virginia / Oregon**.

HA: **Multi-AZ** (failover en región) vs **Multi-Region** (si cae región entera).

### Edge services
| Servicio | Función / casos curso |
|----------|------------------------|
| **CloudFront** | CDN/caché; streaming video, ecommerce, app móvil |
| **Route 53** | DNS fiable; registra/transfiere dominios; políticas: **latencia**, **geolocalización**, **geoproximidad**, **weighted / round robin ponderado**; conecta a LB/EC2 en AWS **y a infraestructura fuera de AWS** |
| **Global Accelerator** | Tráfico por **red privada AWS**; failover rápido; **gaming global**, **servicios financieros** |

Arquitectura global típica: Usuario → dominio custom → **Route 53** (política) → edge **CloudFront** → origen (ALB/ASG/EC2) en región(es)/VPC(s).

### CloudFormation (IaC)
Plantillas declarativas (**qué** recursos, no **cómo** construirlos); CFN llama APIs.  
Misma plantilla → entornos **idénticos** multi-cuenta/región; source control; menos error que consola/CLI manual.

---

## 4. Redes (VPC)

- VPC + CIDR privado. Demo: `10.0.0.0/16` (~65k IPs); AWS admite **/16 a /28**.
- **Subred pública**: internet-facing (web, LB); auto-assign IP pública ON.
- **Subred privada**: DB/sensibles; sin IP pública.
- HA: públicas + privadas en **≥2 AZ**.
- “Pública de verdad” = **IGW** + ruta `0.0.0.0/0` → IGW + asociación a route table (no solo el nombre).

### Conectividad
| Componente | Uso curso |
|------------|-----------|
| **IGW** | VPC ↔ Internet público |
| **VGW** | VPN cifrada on-prem ↔ VPC |
| **NAT Gateway** | Privada → saliente Internet; externos no inician |
| **Client VPN** | Remotos; OpenVPN managed; elástico; sin HW |
| **Site-to-Site VPN** | Sucursal/DC ↔ VPC; HA; migración |
| **PrivateLink** | VPC ↔ servicios/otras VPC **sin** IGW/NAT/IP pública/DX/S2S |
| **Direct Connect** | Fibra dedicada vía partner; ↓latencia ↑BW; video/tiempo real; migrate masiva; híbrido; compliance |
| **Transit Gateway** | Hub VPC + on-prem; peering inter-región |
| **API Gateway** | Crear, publicar, mantener, supervisar y **proteger APIs a cualquier escala** |
| **VPC endpoints** | Conexión **privada** VPC↔servicios AWS compatibles **sin Internet público**; relevante también para **↓ costos de transferencia** (ej. S3, especialmente tráfico fuera de región) |

VPN vs DX:
- VPN: flexible, remoto, escala pequeña; comparte BW de Internet.
- DX: BW dedicado, transferencias grandes.
- Combo: **VPN como failover de DX**; segunda línea DX para HA / **agregación de BW**.

### SG vs NACL
| | Security Group | NACL |
|--|----------------|------|
| Alcance | Instancia/recurso | Subred |
| Estado | **Stateful** | **Stateless** |
| Reglas | Solo **Allow** | Allow y **Deny** |
| Default | Deny inbound; Allow outbound | Allow all in/out |
| Custom | — | Deny all hasta rules + **deny implícito final** |
| Return traffic | Automático si inbound ok | Debe permitirse **explícito** ida y vuelta |

Flujo paquete A→B (subredes distintas): SG-A out → NACL-A out → NACL-B in → SG-B in; retorno inverso (SG auto, NACL no).  
Cliente responsable de proteger subredes (**security in the cloud**).

---

## 5. Almacenamiento

### Tres paradigmas
| Tipo | Modelo | Servicio |
|------|--------|----------|
| Bloque | Actualiza por bloques; baja latencia | Instance Store, **EBS** |
| Objeto | Objeto+metadatos+key; buckets planos | **S3** |
| Archivo | Jerárquico compartido | **EFS**, **FSx** |

Extras: **Storage Gateway**, **Elastic Disaster Recovery**.  
Shared responsibility: fully managed (S3…) / managed (EBS…) / unmanaged (instance store).

### Instance Store vs EBS
| | Instance Store | EBS |
|--|----------------|-----|
| Persistencia | **No** (pierde al stop/terminate) | **Sí** |
| Ubicación | Disco físico del host | Volumen de red |
| Uso | Buffers, caché, temp | DB, FS, apps persistentes |
| Costo | Incluido en instancia | Por tamaño/tipo/IOPS |

EBS: rendimiento en **IOPS** (entradas/salidas por segundo); tipos con distinto precio/perf; cambiar tipo/tamaño on the fly; detach/reattach; migrar AZ vía snapshots.  
Caso curso (app móvil gimnasio/cuello de botella DB): subir a volumen **SSD de mayores IOPS / provisioned IOPS** para workload crítica.  
Snapshots **incrementales** → S3 (redundancia multi-AZ). Cliente: schedule, costo, cifrado, restore.

**Data Lifecycle Manager (DLM)**: políticas por consola/API/CLI/SDK/CFN; target volumen o instancia; excluir root/data; schedule create/retain/delete; tags; **archivado**; **FSR**; **copia cross-region**; **share cross-account**.

### Amazon S3
- Objeto máx **5 TB**; capacidad ilimitada; nombres de bucket **únicos globalmente**.
- Durabilidad **99,999999999% (11 nueves)**.
- Default privado; policies **bucket** (resource) + **IAM** (identity).
- Cifrado reposo (default buckets/objetos nuevos) y tránsito; versionado; **presigned URLs**; **Access Points** (políticas por dataset compartido); logs auditoría.
- Casos: websites estáticos, backups, archives, media, data lakes, fulfillment, imágenes ecommerce.
- **Storage Class Analysis**: recomienda cuándo mover a clase más barata.
- Lifecycle: **transition** / **expiration** (ej. → Standard-IA a 30d; → Deep Archive a 1 año).

| Clase | Notas curso |
|-------|-------------|
| Standard | Uso general; default |
| Intelligent-Tiering | Auto 3 tiers: frecuente / IA / **archive instant**; patrones desconocidos |
| Standard-IA | Infrecuente; ms; backups/DR |
| One Zone-IA | 1 AZ; más barato; datos recreables |
| Express One Zone | 1 AZ; ms de un dígito; hasta **10×** más rápido; requests hasta **−80%** vs Standard |
| Glacier Instant Retrieval | Archive con ms; hasta **−68%** vs Standard-IA |
| Glacier Flexible Retrieval | Expedited **1–5 min (1 a 5 minutos)**; bulk **5–12 h (5 a 12 horas)** sin costo adicional (curso); 1–2 accesos/año |
| Glacier Deep Archive | Más barato; restore default **~12 horas**; retención **7–10 años o más**; compliance finanzas/salud/público |
| S3 Outposts | Objetos on-prem Outposts; residencia local |

**6 componentes de costo S3**: storage | requests/retrieval | transfer + Transfer Acceleration | management/analytics | replication | procesamiento **Object Lambda**.

### EFS
- NFS Linux administrado; miles de mounts concurrentes; escala a **petabytes** auto.
- **Standard (multi-AZ)** vs **One Zone**.
- **EFS Archive**: hasta **−50% / 50 % más bajo** vs EFS-IA; datos pocas veces/año.
- Lifecycle default: → IA tras **30 días** sin acceso; → Archive **90 días**; retorno a Standard al acceder: **off** por defecto.

Heurística: sitio estático → **S3**; DB en EC2 baja latencia → **EBS** (p.ej. SSD mayores IOPS); colaboración multi-nodo → **EFS**.

### FSx (por variante)
| Variante | Casos curso |
|----------|-------------|
| Windows File Server | Migrar file servers Windows, híbrido, ↓ costo SQL, VDI/streaming |
| NetApp ONTAP | Migración, apps modernas, data mgmt, continuidad |
| OpenZFS | NFS v3/v4/v4.1/v4.2; migrate, analytics, CMS, Dev/Test |
| Lustre | ML, HPC, big data, media |

### Storage Gateway
| Tipo | Comportamiento |
|------|----------------|
| **S3 File Gateway** | Apps on-prem ven file server; writes → S3 + cache hot local |
| **Volume Gateway — Cached** | iSCSI; primary en cloud; cache local hot |
| **Volume Gateway — Stored** | Dataset completo local; backup async vía EBS snapshots |
| **Tape Gateway** | VTL a software backup existente; tapes virtuales → S3 (+ Glacier) |

### Elastic Disaster Recovery
Réplica **block-level continua** física/virtual/cloud → AWS; **RTO minutos**; pruebas no disruptivas; sin DC secundario always-on. Casos: healthcare (PHI), finance, manufacturing.

---

## 6. Bases de datos

Shared responsibility:
- Unmanaged: MySQL en EC2.
- Managed: RDS (cliente config/queries).
- Fully managed: Aurora / DynamoDB (schema + access).

### RDS
Motores: Aurora, MySQL, PostgreSQL, MariaDB, Oracle, SQL Server (+ mención **IBM DB2** en demo).  
**Multi-AZ**: standby otra AZ; **failover automático** sin intervención.  
Read replicas; backups automáticos + snapshots manuales; **Performance Insights**.  
Seguridad: aislamiento VPC, cifrado transit/rest. Buena práctica: **subredes privadas**.  
**Capa gratuita / Free Tier (demo RDS):** al elegirlá se **deshabilitan** opciones de HA/Multi-AZ/durabilidad (single-AZ); en “producción” aparecen standby y réplicas de lectura.

### Aurora
Compat MySQL / PostgreSQL / mención **DSQL**.  
Hasta **15** réplicas multi-AZ; perf **5× MySQL** / **3× PostgreSQL**.  
Storage auto **10 GB → 128 TB**; **6 copias en 3 AZ**; disponibilidad **99,99%**.  
Backup continuo a S3; **PITR hasta 35 días**.

### DynamoDB
NoSQL serverless; key-value/document; esquema flexible; latencia **ms de un dígito**; Global Tables.  
Disponibilidad **99,999%**; réplica en **3 instalaciones**/región; distribuye datos entre **varios servidores y SSD**; auto-scale; cifrado **KMS**.  
Partition key obligatoria; sort key opcional.  
**Query** (por clave, rápido) vs **Scan** (atributos no-clave, más lento).  
**DAX** = acelerador/cache delante de DynamoDB.  
Prime Day **2024**: pico **146.000.000 req/s** (ventana citada **48 h**).

### ElastiCache
Redis / **Valkey** / Memcached (+ opción **serverless**).  
Latencia **microsegundos**; cache en **RAM** — curso: cientos/miles de veces más rápido que disco. Reduce carga vs agrandar RDS.  
Flujo: App → cache **HIT** → cliente; **MISS** → RDS → populate cache → cliente.  
Casos: sessions, leaderboards, CMS delivery. Multi-AZ replication; TLS/cifrado.

### DocumentDB / Neptune / Blockchain / Backup
- **DocumentDB** (Mongo-compatible): JSON schema dinámico; hasta **15** réplicas; storage auto hasta **64 TB** (pasos 10 GB); CMS, catálogos, perfiles.
- **Neptune**: property graph + RDF; miles de millones de relaciones en ms; hasta **64 TB**; social graphs, fraud, recomendaciones.
- **Managed Blockchain**: supply chain / food safety (mencionado).
- **AWS Backup**: panel único EBS, EFS, RDS, DynamoDB, **on-prem**; schedules; encrypt; cross-region DR; auditoría compliance.

---

## 7. AI / ML / Analytics

### Conceptos
IA ⊃ ML ⊃ Deep Learning ⊃ Generative AI (FM/LLM).  
Pila AWS: (1) AI prebuilt (2) SageMaker AI (3) frameworks + infra (EC2 ML, EMR, ECS; PyTorch, MXNet, TensorFlow).

### Servicios AI (one-liners curso)
| Servicio | Función |
|----------|---------|
| Comprehend | NLP: frases clave, idioma, sentimiento |
| Polly | Texto → voz |
| Transcribe | Audio → texto (+ speaker ID, vocab, realtime) |
| Translate | Traducción realtime/batch |
| Kendra | Búsqueda empresarial contextual |
| Rekognition | Objetos/personas/texto/escenas en imagen/video S3 |
| Textract | OCR docs/formularios/tablas |
| Lex | Chatbots NLU + ASR |
| Personalize | Recomendaciones con histórico |

### GenAI
| Servicio | Notas |
|----------|-------|
| **SageMaker JumpStart** | Hub FM + soluciones one-click; fine-tune |
| **Bedrock** | FM Amazon + terceros (**Claude**, **Stable Diffusion**…); API unificada; privado con tus datos |
| **Q Business** | Q&A/acciones sobre repos empresariales |
| **Q Developer** | Code assist C#, Java, JS, Python, TypeScript; IDE |

**SageMaker AI**: build/train/deploy; IDE; no-code para analistas; MLOps; cientos pretrained.

### Analytics — patrones y pipeline
- **ETL**: extract → transform → load warehouse.  
- **ELT**: extract → load lake → transform.  
- **EL**: datos ya usable, sin transform.

Etapas:  
1. Ingest: **Kinesis Data Streams** (realtime, multi-consumidor; ej. mercados financieros) / **Data Firehose** (near-realtime → lakes/warehouses en segundos)  
2. Store: **S3** data lake / **Redshift** warehouse (columnar MPP, petabytes)  
3. Catalog: **Glue Data Catalog**  
4. Process: **Glue ETL** (visual/scripts) / **EMR** (Spark/Hadoop/Hive)  
5. Query/viz: **Athena** (serverless SQL sobre S3 **y fuentes híbridas / fuera de AWS**, pay per query) / Redshift / **QuickSight** (+ Q lenguaje natural) / **OpenSearch**

**Pipeline ecommerce (8 pasos curso):**  
ML recomendaciones → **DynamoDB** histórico → **Kinesis** ← DynamoDB → **Firehose** (+ **Lambda** JSON→CSV) → **S3** lake → **Glue Catalog** → **Athena** | **SageMaker** train.

---

## 8. Seguridad

### AuthN vs AuthZ
Autenticación = quién eres; autorización = qué puedes hacer.

### Shared responsibility
Cliente: datos, apps, SO (según servicio), IAM, qué ejecutar.  
AWS: software base, virtualización, HW, regiones/AZ/edge.

Controles: **prevenir | proteger | detectar/responder**.

### IAM
- Root: súper-admin; **MFA obligatorio**; no uso diario.
- Default: **deny all** → allow explícito (**least privilege**).
- Identidades: Users, Groups, **Roles** (credenciales **temporales**; assume role; federation).
- Policies JSON: **Effect** Allow\|Deny + **Action** (API) + **Resource** (ARN).
- **IAM Identity Center**: SSO / federated identity corporativa.
- **IAM Access Analyzer**: acceso externo; refinar least privilege.

### Secrets / ops
**Secrets Manager** (rotar DB creds, API keys) | **Systems Manager** (vista centralizada de nodos multi-cuenta/región/**híbrido y multinube**; patches, inventario, OS details, automatizar usuarios/registro).

### DDoS / red / apps
- **DoS** = 1 atacante; **DDoS** = botnet.
- Ejemplo: **UDP reflection** (spoof return IP → flood).
- Security Groups filtran a **escala de región AWS** (no solo host OS).
- Preferir **ELB** delante de la app.
- **Shield Standard**: **gratis** en **ELB, CloudFront, Route 53**.
- **Shield Advanced**: pago; mitigación sofisticada + diagnósticos; integración CF/R53/ELB.
- **WAF**: Web ACL (IP/firmas/ML).

### Datos
En reposo / en tránsito (TLS, HTTPS, **ACM**).  
- S3: cifrado default buckets/objetos nuevos.  
- EBS: volúmenes + snapshots.  
- DynamoDB: SSE vía **KMS** (curso: habilitado).  
- **KMS**: keys **nunca salen** de KMS; disable keys; IAM control.  
- **Macie**: ML para PII en S3 / compliance.
- **ACM (AWS Certificate Manager)**: certificados TLS/SSL centralizados; protege servicios AWS y recursos conectados **on-prem**.

### Detectar / responder
| Servicio | Rol |
|----------|-----|
| **Inspector** | Assessments EC2, containers, **Lambda**; findings + reco |
| **GuardDuty** | Threat intel + anomaly + ML; remediación con **Lambda** |
| **Detective** | Root cause; graphs/timeline |
| **Security Hub** | Agrega findings → **Insights**; ↓TTR; auto-remediation |

**Marketplace security**: threat detection/prevention | IAM | data protection | compliance/governance.

---

## 9. Monitoreo, cumplimiento, gobernanza

Progresión: **Proteger → Supervisar → Auditar → Cumplir**.

### CloudWatch
Métricas (built-in + custom) | Alarmas (umbral → acción, integra **SNS**/email/SMS) | Dashboards | Logs.  
Beneficio curso: ↓ **MTTR**; mejora **TCO**; insights de utilización.

### CloudTrail
Auditoría de **todas** las API calls (quién, cuándo, IP, respuesta).  
Event history **90 días gratis** en consola; logs → S3; evidencia **PCI / HIPAA**; integridad validable; enviar a otra cuenta.  
**CloudTrail Insights**: anomalías de volumen API / error rate.

### Cumplimiento y config
- **Artifact**: (1) **Acuerdos** (p.ej. HIPAA, org-wide) (2) **Informes** de auditores terceros under-demand.
- **Config**: inventario/histórico; reglas compliance; notify non-compliance; **acciones automáticas de remediación**.
- **Audit Manager**: evidencia automática; marcos prebuilt; integridad solo lectura.

### Organizations / Control Tower / catálogo
- **Organizations**: al crear la organización se crea automáticamente una **raíz (root)**; management + member accounts; **OU**; **SCP / Service Control Policies** (permisos máximos por OU/cuenta); **facturación consolidada** + descuentos a nivel top.
- **Control Tower**: landing zone best practices; **Account Factory**; **guardrails/controles**; dashboard compliance.
- **Service Catalog**: catálogo aprobado self-service.
- **License Manager**: **BYOL** (Microsoft, etc.) en Dedicated Hosts y **WorkSpaces**.
- **AWS Health / Personal Health Dashboard**: vista personalizada del estado de servicios y alertas que afectan tus recursos; API con Premium Support.

### Trusted Advisor — 6 categorías
1. Cost optimization  
2. Performance  
3. Security  
4. Fault tolerance  
5. Operational excellence  
6. Service limits / quotas  

Core checks en todos los planes; **suite completa** desde **Business+**.  
Ejemplos curso: MFA root off; EC2 underutilized; EBS sin backup / infrautilizados; EIP no asociados; EFS perf; Lambda runtimes obsoletos; SG abiertos / puertos; rotar IAM keys; RDS **sin Multi-AZ**; S3 versioning off; cuota VPC **>80%**; integración con WA Tool.

---

## 10. Precios, Support, Marketplace

### 3 principios
1. **Pay as you go**  
2. **Save when you commit** (SP / RI)  
3. **Pay less by using more** (tiers, ej. S3)

### Drivers
**Compute** | **Storage** | **Data transfer OUT**.  
Ingress / same-region service transfer: generalmente gratis (hay excepciones).  
Egress agregado; más GB → menos $/GB.

### Herramientas FinOps
| Herramienta | Uso |
|-------------|-----|
| Billing dashboard | Forecast, top services, pagos |
| **Budgets** | Presupuestos + alertas (cost/uso/SP/RI coverage) |
| **Cost Explorer** | Tendencias, forecast, RI recommendations; **tags** |
| **Pricing Calculator** | Estimar antes de desplegar |
| Organizations consolidated billing | Una factura; volume discounts |
| **Compute Optimizer** | Right-size |

**Tags**: metadatos Prod/proyecto/depto → cost allocation.

### Pricing Calculator (bloque docs del curso)
- **Pública**: sin cuenta AWS.  
- **In-console**: requiere cuenta; APIs; importa usage histórico hasta **13 meses**; modela cambios de **SP/RI**; rates before/after discount.  
- **Workload estimate**: apps/recursos; **todas** las cuentas; **gratis**; inmediato.  
- **Bill estimate**: solo management/standalone; incluye último mes consolidado + commitments activos; modela sin alterar bill real; **5 gratis/mes**, luego **$2** c/u (**fallo de generación no cuenta** ni se cobra).  
- Estimación ≠ factura real: **no incluye impuestos**; fees reales dependen del uso.

### Patrones de optimización (curso)
- Right-size EC2/RDS + **Compute Optimizer**.
- Spot (≤90%); Auto Scaling; terminar EBS/snapshots/EIP huérfanos.
- RDS: read replicas / **ElastiCache** vs scale-up primario.
- S3: Intelligent-Tiering / Glacier; lifecycle (ej. backups con retención → expire **30 días**).
- **Lambda comprime** objetos de texto al upload.
- Minimizar cross-AZ e Internet egress.
- **VPC endpoints** hacia S3 ↓ costo de transferencia (esp. fuera de región).

### Planes Support (SLAs curso)
| Plan | Respuesta clave | Trusted Advisor | TAM |
|------|-----------------|-----------------|-----|
| **Basic** (gratis) | Docs, re:Post, PHD, customer service 24/7 | Core | No |
| **Developer** | Menos de **24 h** guidance; menos de **12 h** sistema dañado | Core | No |
| **Business** (mín. prod) | Menos de **4 h** prod degraded; menos de **1 h** prod down; phone; **IEM** con **tarifa adicional** | **Full** | No |
| **Enterprise On-Ramp** | Menos de **30 min** business-critical down | Full | **Pool** de TAMs |
| **Enterprise** | Menos de **15 min** mission-critical | Full + reco priorizadas cuenta | **TAM designado** |

TAM: contacto principal; arquitectura, costos, programas AWS.

### Otros recursos de soporte / ecosistema
- **re:Post**: Q&A comunidad; aloja **Knowledge Center** (artículos/videos FAQ).
- **Centro de confianza y seguridad (Trust & Safety)**: denunciar actividad/contenido abusivo en AWS.
- **Professional Services**: consultoría por proyecto (migraciones, auditorías seguridad, tuning…).
- Autoayuda: guías de usuario, SDK, blogs, **documentos técnicos / whitepapers** (también vía Artifact / centro de cumplimiento; riesgo y seguridad).
- **Marketplace**: catálogo ISV; buscar/probar/comprar; free/paid; **pago por uso** y **suscripciones anuales**; reseñas y precios por listing; **billing consolidado** en la cuenta AWS.
  - Categorías curso: **SaaS** (proyectos, marketing, colaboración/archivos) | **ML/IA** (modelos prediseñados visión/NLP; algoritmos train) | **Datos/análisis** (BI/visualización; integración de datos) | además seguridad/redes/almacenamiento.
  - Por sector: ej. **sanidad** — proteger registros de pacientes; ML sobre historial clínico / riesgos.
  - Categorías seguridad Marketplace: threat detect/prevent | IAM | data protection | compliance/governance.
- **APN**: partners tech/consulting; ejemplo retail web en AWS + partner ML para personalización.
  - Beneficios de ser partner: **financiación**, **eventos** (webinars/talleres), **Training & Certification** para socios.

### Diagrama curso — optimización de costos (EC2 + RDS + S3 en VPC)
1. **EC2**: right-size + **Compute Optimizer** + Spot (hasta ~90%) para no crítico.  
2. **Auto Scaling** (+ ELB): quita exceso cuando baja la demanda.  
3. **RDS**: right-size; **escalado automático de almacenamiento**; **read replicas** (escala lecturas horizontal vs agrandar primary); **ElastiCache** ↓ carga primary.  
4. **S3**: clases (Intelligent-Tiering / Glacier Deep Archive…); **VPC endpoints** ↓ transfer; Lambda comprime uploads texto; lifecycle (ej. 10 años de backups diarios → solo **30 días**).

---

## 11. Migración

### 3 fases
| Fase | Actividad | Herramientas |
|------|-----------|--------------|
| **Evaluar** | Business case, readiness | **Migration Evaluator** (escenarios TCO, reuse licenses) |
| **Movilizar** | Plan, gaps, dependencias | **Application Discovery Service**, **Migration Hub** (también tracking; gratis) |
| **Migrar y modernizar** | Move/validate | **Application Migration Service (MGN)**, **DMS**, DataSync, Transfer Family, **Snow Family** |

### AWS CAF — 6 perspectivas → plan de acción
| Perspectiva | Roles ejemplo |
|-------------|---------------|
| Business | Finance, budget owners, strategic, business managers |
| People | HR, recruiters, people managers |
| Governance | CIO, program managers, enterprise architects, BA, portfolio |
| Platform | CTO, IT managers, solutions architects |
| Security | CISO, security managers/analysts |
| Operations | IT ops / support managers |

### 7 Rs (ES / EN / alias)
| R | Alias |
|---|-------|
| **Rehost** | Realojar / **lift and shift** (curso: ahorros TCO citados “hasta 130%” sin optimizar — afirmación del curso, no SLA) |
| **Relocate** | Reubicar (VMs/containers ya → otro host/cloud) |
| **Replatform** | Redefinir plataforma / **lift, tinker and shift** (ej. MySQL→RDS/Aurora sin rewrite) |
| **Refactor** | Refactorizar / **re-architect** (código nuevo; cloud-native) |
| **Repurchase** | Recomprar / **drop and shop** → SaaS (ej. CRM→Salesforce) |
| **Retain** | Retener / stay put |
| **Retire** | Retirar; a menudo **>10%** del portafolio ya muerto |

### Herramientas — matices
- **MGN**: réplica; downtime mínimo; modernizar en tránsito; any compatible OS; cross-region.
- **DMS**: homogénea y **heterogénea**; **origen sigue online**; continuous replication; TB-scale.
- **SCT**: convierte schema/código; **estima esfuerzo**; marca lo no auto-convertible.
- **DataSync**: online; encrypt, throttle, schedule → S3 etc.
- **Transfer Family**: FTP/SFTP/FTPS → S3/EFS.
- **Snowball Edge Storage Optimized**: offline/edge; **NVMe**; multi-PB; cuando BW limitado / sin Internet / DX no viable.

---

## 12. Well-Architected + especializados

### 6 pilares
| Pilar | Foco curso |
|-------|------------|
| Excelencia operativa | Run/monitor; automatizar (DevOps, CFN); aprender de fallos; CloudWatch |
| Seguridad | Least privilege; cifrar; CloudTrail; defense in depth |
| Fiabilidad | Diseño ante fallos; multi-AZ/región/serverless; ASG+ELB; backups; test recovery |
| Eficiencia rendimiento | Right-size; managed/serverless; edge (CloudFront); Compute Optimizer |
| Optimización de costos | Right-size; Spot/SP; Budgets/Explorer; apagar idle |
| Sostenibilidad | Eficiencia energética; evitar always-on (Lambda, RDS más pequeño); ↓ carbono |

Herramienta **AWS WA**: gratis; workload → preguntas por pilar; marcar N/A; plan mejoras; IAM/API.

Principios: capacidad necesaria; probar a escala prod; arquitectura evolutiva; tests automatizados; data-driven; **game days**.

### Principios por pilar (anexo del TXT)
| Pilar | Prácticas citadas |
|-------|-------------------|
| Operativa | Automatizar cambios con código (CloudFormation); aprender de fallos/incidentes; procesos claros + CloudWatch continuo |
| Seguridad | Least privilege IAM; cifrar reposo/tránsito (KMS); trazabilidad CloudTrail |
| Fiabilidad | Diseñar para fallos + multi-AZ; ASG + ELB autorecovery; **escalar horizontal** (muchos nodos chicos vs un monstruo) |
| Rendimiento | Preferir managed (DynamoDB, SQS…); serverless Lambda (sin idle servers); acercar datos (CloudFront) |
| Costos | Right-sizing; Cost Explorer + Budgets; Spot / Savings Plans |
| Sostenibilidad | Minimizar ociosos; software eficiente (menos cómputo) |

### Ejemplo floristería (deltas por pilar)
Baseline: EC2 web + RDS + S3 imágenes (picos San Valentín / Día de la Madre).  
- **Ops**: ASG + IaC + autorecovery  
- **Sec**: patches EC2, least-privilege IAM, encrypt rest/transit  
- **Rel**: multi-AZ + **CloudWatch** recovery  
- **Perf**: **Compute Optimizer** + Lambda events sized + CloudFront imágenes  
- **Cost**: Spot + Savings Plans + Budgets/Cost Explorer  
- **Sust**: **Cost & Usage Report (CUR) / Informe de costo y uso** + elastic/serverless (menos always-on)

### Servicios especializados
| Área | Servicios / notas |
|------|-------------------|
| Dev/CI | **CodeBuild** (CI managed: compile/test/artifacts; escala auto; **pagas solo tiempo de compilación**) \| **CodePipeline** (CI/CD release) \| **CodeDeploy** (deploy automatizado; citado en anexo CI/CD junto a Pipeline/Build) \| **X-Ray** (tracing) \| **AppSync** (GraphQL: cliente pide **solo los datos que necesita**) \| **Amplify** (auth, API, storage, hosting) |
| Enterprise | **Connect** (contact center IA + **IVR**; callback/chat) \| **SES** (email alto volumen) |
| End-user | **AppStream 2.0** (stream desktop; **desktop→SaaS sin rewrite**) \| **WorkSpaces** (VDI) \| **WorkSpaces Secure Browser** (web privada/SaaS **sin cliente VPN**/software client) |
| IoT | **IoT Core** — **autenticación mutua** + cifrado E2E; protocolos varios. Ejemplos: cámaras seguridad, comederos mascotas, riego inteligente |

### Patrones demo finales
1. API Gateway → Lambda → DynamoDB + **X-Ray** (rastrea todo el camino).  
2. S3 static + formulario → API GW → Lambda → **SES**.  
3. **Connect** + CloudFront + Lambda (callback / chat cuando cola larga).

### AWS Architecture Center (anexo del TXT)
Portal oficial (`https://aws.amazon.com/architecture/`): arquitecturas de referencia, patrones, best practices, guías de decisión (+ pack de iconos).

```
AWS Architecture Center
├── Reference Architecture Diagrams  → casos reales; diagramas E2E; servicios; flujos; consideraciones
│                                      (puntos de partida validados, no plantillas rígidas)
├── Prescriptive Guidance
│   ├── Guides  → visión estratégica (arquitectos, managers, líderes)
│   └── Patterns → implementación práctica
└── Well-Architected Framework
```

### Nota sobre el final del archivo de apuntes
Tras Pricing Calculator / Architecture Center, el TXT incluye bloque FAQ/marketing de terceros (cursos, “Croma”, menciones erróneas p.ej. Google Cloud).  
**Prioridad de verdad para el agente:** Módulos 1–13 del curso + anexos Architecture Center / WA / Pricing Calculator. No tratar el FAQ promocional como fuente canónica.
