# FinServe AKS Infrastructure

## Diagram
```mermaid
graph TD
  DevOps[Azure DevOps] -->|Terraform| Azure[Azure]
  Azure --> VNet[VNet + Subnet]
  VNet --> AKS[AKS Cluster]
  VNet --> VM[Linux VM (legacy)]
  DevOps --> ACR[Azure Container Registry]
  ACR --> AKS
  AKS --> App[Sample App (NGINX/Hello)]
