# ☸️ Tech Challenge - Infraestrutura Kubernetes (EKS)

Repositório responsável pelo provisionamento do cluster **Amazon EKS** e deploy dos manifests Kubernetes da aplicação Tech Challenge Fase 3 da FIAP.

## 🏗️ Arquitetura

```
┌─────────────────────────────────────────────────────────────────┐
│                        AWS us-east-1                            │
│                                                                 │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │                    VPC (10.0.0.0/16)                     │  │
│  │                                                          │  │
│  │  ┌─────────────────────────────────────────────────┐    │  │
│  │  │               EKS Cluster v1.31                  │    │  │
│  │  │           tech-challenge-cluster                 │    │  │
│  │  │                                                  │    │  │
│  │  │  ┌──────────────────────────────────────────┐  │    │  │
│  │  │  │           Node Group (t3.small)           │  │    │  │
│  │  │  │  ┌──────────────────────────────────┐    │  │    │  │
│  │  │  │  │   Namespace: tech-challenge       │    │  │    │  │
│  │  │  │  │                                  │    │  │    │  │
│  │  │  │  │  ┌─────────────────────────────┐ │    │  │    │  │
│  │  │  │  │  │ Deployment: tech-challenge-  │ │    │  │    │  │
│  │  │  │  │  │ app (1 replica)             │ │    │  │    │  │
│  │  │  │  │  │ Image: vitorvieira12/tech-  │ │    │  │    │  │
│  │  │  │  │  │ challenge-app:latest        │ │    │  │    │  │
│  │  │  │  │  └──────────────┬──────────────┘ │    │  │    │  │
│  │  │  │  │                 │                 │    │  │    │  │
│  │  │  │  │  ┌──────────────▼──────────────┐ │    │  │    │  │
│  │  │  │  │  │ Service: LoadBalancer        │ │    │  │    │  │
│  │  │  │  │  │ Port 80 → 8080              │ │    │  │    │  │
│  │  │  │  │  └─────────────────────────────┘ │    │  │    │  │
│  │  │  │  │                                  │    │  │    │  │
│  │  │  │  │  ┌─────────────────────────────┐ │    │  │    │  │
│  │  │  │  │  │ HPA: min=1 / max=3          │ │    │  │    │  │
│  │  │  │  │  │ CPU > 70% → scale up        │ │    │  │    │  │
│  │  │  │  │  └─────────────────────────────┘ │    │  │    │  │
│  │  │  │  └──────────────────────────────────┘    │  │    │  │
│  │  │  └──────────────────────────────────────────┘  │    │  │
│  │  └─────────────────────────────────────────────────┘    │  │
│  │                                                          │  │
│  │  ┌──────────────┐   ┌────────────────────────────────┐  │  │
│  │  │ API Gateway  │   │ RDS PostgreSQL (infra-db repo) │  │  │
│  │  │ (HTTP API)   │   │ tech-challenge-db              │  │  │
│  │  └──────────────┘   └────────────────────────────────┘  │  │
│  └──────────────────────────────────────────────────────────┘  │
│                                                                 │
│  ┌──────────────────┐                                         │
│  │ S3 Bucket        │                                         │
│  │ Terraform State  │                                         │
│  └──────────────────┘                                         │
└─────────────────────────────────────────────────────────────────┘
```

## 🛠️ Tecnologias

| Tecnologia | Versão | Propósito |
|---|---|---|
| Terraform | 1.6.0 | Infraestrutura como código |
| AWS EKS | 1.31 | Cluster Kubernetes gerenciado |
| AWS API Gateway | HTTP API v2 | Roteamento de APIs |
| Kubernetes | 1.31 | Orquestração de containers |
| HPA | v2 | Auto-scaling horizontal |
| New Relic | - | Monitoramento |
| GitHub Actions | - | CI/CD automático |

## 📋 Pré-requisitos

- AWS CLI + kubectl configurados
- Terraform 1.6.0+
- Permissões AWS: AmazonEKSFullAccess, AmazonEC2FullAccess, IAMFullAccess

## 🔐 Secrets necessários (GitHub Actions)

| Secret | Descrição |
|---|---|
| `AWS_ACCESS_KEY_ID` | Chave de acesso AWS |
| `AWS_SECRET_ACCESS_KEY` | Chave secreta AWS |
| `AWS_REGION` | Região AWS (us-east-1) |
| `DB_USERNAME` | Usuário do banco |
| `DB_PASSWORD` | Senha do banco |
| `JWT_SECRET` | Chave JWT |
| `NEW_RELIC_LICENSE_KEY` | Chave New Relic |
| `LAMBDA_FUNCTION_ARN` | ARN da Lambda de auth |
| `RDS_ENDPOINT` | Endpoint do RDS |

## 🚀 Deploy

### Automático (CI/CD)
Push para `main` dispara:
1. Validação Terraform
2. Criação/atualização do EKS cluster
3. Aplicação dos manifests Kubernetes
4. Rollout da aplicação

### Manual
```bash
cd terraform/

# Inicializar
terraform init \
  -backend-config="bucket=tech-challenge-tfstate-vitorvieira12" \
  -backend-config="region=us-east-1"

# Aplicar
terraform apply \
  -var="lambda_function_arn=SEU_LAMBDA_ARN" \
  -var="rds_endpoint=SEU_RDS_ENDPOINT"

# Configurar kubectl
aws eks update-kubeconfig \
  --region us-east-1 \
  --name tech-challenge-cluster

# Aplicar manifests
kubectl apply -f k8s-manifests/
```

## 📦 Recursos provisionados

### Terraform (AWS)
| Recurso | Configuração |
|---|---|
| EKS Cluster | v1.31, us-east-1 |
| Node Group | t3.small, min=1, max=3 |
| VPC + Subnets | Public/Private, Multi-AZ |
| API Gateway | HTTP API v2 |
| IAM Roles | EKS + Node Group |

### Kubernetes
| Recurso | Configuração |
|---|---|
| Namespace | tech-challenge |
| Deployment | 1 réplica, rolling update |
| Service | LoadBalancer (NLB), porta 80 |
| HPA | min=1, max=3, CPU 70% |
| ConfigMap | Configs da aplicação |
| Secrets | DB credentials + JWT + New Relic |

## 🔄 CI/CD Pipeline

```
Push → main
    ├── terraform validate
    ├── terraform apply (EKS)
    ├── kubectl apply namespace + configmap
    ├── kubectl create secret (app-secrets + newrelic-secret)
    ├── kubectl apply deployment + service + hpa
    └── kubectl rollout status (aguarda pod healthy)
```

## 📁 Estrutura

```
tech-challenge-infra-k8s/
├── .github/
│   └── workflows/
│       └── terraform.yml         # Pipeline CI/CD
├── terraform/
│   ├── main.tf                   # Backend + providers
│   ├── variables.tf              # Variáveis
│   ├── outputs.tf                # Outputs do cluster
│   ├── eks.tf                    # Cluster EKS + node groups
│   ├── vpc.tf                    # VPC + subnets + security groups
│   └── api-gateway.tf            # API Gateway HTTP
├── k8s-manifests/
│   ├── namespace.yaml            # Namespace tech-challenge
│   ├── configmap.yaml            # Configurações da app
│   ├── secret.yaml               # Template (valores injetados pelo CI)
│   ├── deployment.yaml           # Deployment da aplicação
│   ├── service.yaml              # Service LoadBalancer
│   └── hpa.yaml                  # HorizontalPodAutoscaler
└── README.md
```

## 📊 Monitoramento (New Relic)

O agente New Relic está configurado via:
- **JVM Agent**: `-javaagent:/opt/newrelic/newrelic.jar`
- **License Key**: injetada via Kubernetes Secret
- **App Name**: `Tech Challenge - Oficina`

Acesse o dashboard em: https://one.newrelic.com

## 🤝 Colaborador avaliador

- **soat-architecture** — adicionado como colaborador para avaliação

## 📌 Decisões de Arquitetura

- **t3.small** escolhido por compatibilidade com Free Tier AWS e redução de custos
- **1 réplica inicial** com HPA para escalar automaticamente sob carga
- **RollingUpdate** com maxSurge=1, maxUnavailable=1 para zero-downtime deployments
- **progressDeadlineSeconds=900** (15 min) para acomodar startup lento do Spring Boot + New Relic
