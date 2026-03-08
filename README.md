# Tech Challenge - Infraestrutura Kubernetes

Provisionamento de AWS EKS, API Gateway e manifests Kubernetes usando Terraform.

## Recursos Provisionados

- AWS EKS Cluster (Kubernetes 1.28)
- API Gateway HTTP API
- Node Groups com Auto Scaling
- VPC e Subnets
- IAM Roles e Policies
- Load Balancer Controller
- HPA (Horizontal Pod Autoscaler)

## Estrutura

```
tech-challenge-infra-k8s/
├── terraform/
│   ├── main.tf
│   ├── eks.tf               # Cluster EKS
│   ├── api-gateway.tf       # API Gateway HTTP
│   ├── vpc.tf               # VPC e Subnets
│   ├── iam.tf               # IAM Roles
│   ├── variables.tf
│   └── outputs.tf
├── k8s-manifests/
│   ├── namespace.yaml
│   ├── deployment.yaml
│   ├── service.yaml
│   ├── hpa.yaml
│   ├── configmap.yaml
│   └── secrets.yaml
├── .github/workflows/
│   └── terraform.yml
└── README.md
```

## Deploy

### 1. Terraform Infrastructure

```bash
cd terraform
terraform init
terraform plan
terraform apply
```

### 2. Configure kubectl

```bash
aws eks update-kubeconfig --region us-east-1 --name tech-challenge-cluster
kubectl get nodes
```

### 3. Deploy Application

```bash
cd k8s-manifests
kubectl apply -f namespace.yaml
kubectl apply -f configmap.yaml
kubectl apply -f secrets.yaml
kubectl apply -f deployment.yaml
kubectl apply -f service.yaml
kubectl apply -f hpa.yaml
```

## API Gateway Routes

- `POST /auth` → Lambda (autenticação)
- `/*` → EKS ALB (aplicação)

## Monitoramento

- CloudWatch Container Insights
- Metrics Server para HPA
- ALB Access Logs

## Custos Estimados

- EKS Control Plane: $73/mês
- EC2 Nodes (2x t3.medium): ~$60/mês
- Load Balancer: ~$16/mês

**Total**: ~$150/mês


