# Azure AppService Terraform PoC

## Objective
Deploy a secure AppService infra in Azure using Terraform and Azure DevOps CI/CD.

## Structure
- `terraform/` - Terraform configuration; modules and env-specific roots.
- `app/` - sample application - for this case empty
- `.azure-pipelines/` & `azure-pipelines.yml` - CI/CD pipeline.

## Prerequisites
- Azure subscription.
- Azure CLI logged in.
- Azure DevOps project with a service connection to Azure (ARM).
- Terraform >= 1.3 installed locally if running manually.

## Quick bootstrap
1. Create Storage Account & container for TF backend:
   - Resource Group: `tfstate-rg`
   - Storage: `tfstatestoragetest`
   - Container: `tfstatefile`
2. Create Azure DevOps Service Connection with a service principal/managed identity that has access to target subscription.
3. In Azure DevOps pipeline variables set:
   - `environment` (dev|stage|prod)
   - `webAppName` etc.
4. To run locally (dev):
   ```bash
   cd terraform/envs/dev
   terraform init
   terraform plan -var-file=terraform.tfvars
   terraform apply -var-file=terraform.tfvars
5. Since AppService is PaaS service it can sit in VNET or be standalone

-------------------
## Additional notes

Goal is to deploy a secure, environment-parameterized Azure AppService hosting a web app. Secure elements and practices included:


Resource Group per environment 
App Service Plan + App Service 
Storage Account to hold Tf remote state (AzureRM backend) with blob locking.
Key Vault for secrets/certificates the app reads secrets through its Managed Identity.
User-Assigned / System-Assigned Managed Identity for the App Service to access Key Vault (there are no secrets in the repo).
Application Insights for telemetry.
VNet Integration + Private Endpoint (optional) — notes for making App Service talk to private resources (optional for increased security).


CI/CD via Azure DevOps:
Pipeline Stage A: terraform plan (PR validation)
Pipeline Stage B: terraform apply (auto for dev, manual approval for prod)
Pipeline Stage C: build & deploy app (dotnet/node/java etc) using azure web app deploy (zip/cd)

Multi-environment strategy wit either terraform workspaces or (preferred here) per-environment tfvars files + separate state key per environment in remote backend (recommended).


Security features:

Managed Identities & Key Vault Access policies (or RBAC).
terraform remote state with storage account and container (locking via blob).
Least Privilege azure ad Service Principal for CI/CD (used by the pipeline).
Avoid storing secrets in repo — use prod, dev etc. secrets as pipeline variables / key vault.