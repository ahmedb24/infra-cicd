# CI/CD Pipeline Workflow

## Stages
1. **Terraform Stage**
   - Validates and applies infra with `terraform plan` & `apply`.
   - Supports staging and production via variables.

2. **Build & Push**
   - Docker builds sample app image.
   - Push to ACR.

3. **Deploy to AKS**
   - Helm deploys image from ACR.
   - RBAC enforced.

4. **Validation**
   - Curl test endpoint for availability.
   - Rollback if failed.

5. **Security**
   - Terraform scan (Checkov).
   - Image scan (Trivy).
   - Patch Linux VM.
   - Secrets stored in Key Vault.

## Branch Policies
- PR approval required before merge.
- Only approved branches deploy to production.
