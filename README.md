# azure-container-infrastructure

Terraform infrastructure for deploying a containerized full-stack application (frontend client + backend API) on Azure Container Apps with Azure Database for MySQL Flexible Server, Azure Container Registry, and Azure Key Vault.

## Architecture

```
Internet
   │
   ▼
[Azure Container Apps — client]   (public HTTPS ingress, port 3000)
   │  internal HTTP
   ▼
[Azure Container Apps — server]   (internal ingress only, port 8080)
   │  VNet + Private Endpoint (privatelink.mysql.database.azure.com)
   ▼
[Azure Database for MySQL Flexible Server]
```

- **Networking (`modules/networking`)**: Single VNet with a delegated subnet for the Container Apps Environment, a subnet for Private Endpoints, a Private Endpoint for MySQL, and a `privatelink.mysql.database.azure.com` Private DNS Zone linked to the VNet.
- **Registry (`modules/acr`)**: Azure Container Registry. Container Apps pull images using a dedicated User-Assigned Managed Identity with the `AcrPull` role.
- **Database (`modules/mysql`)**: Azure Database for MySQL Flexible Server with a randomly generated admin password.
- **Key Vault (`modules/keyvault`)**: RBAC-authorized Azure Key Vault storing database credentials, connection string, and application secrets (`Key Vault Secrets User` for the Container Apps, `Key Vault Secrets Officer` for Terraform).
- **Resource Group (`modules/resource_group`)**: Creates a new Resource Group or references an existing one based on `deploy_resource_group`.

## Repository Structure

```
azure-container-infrastructure/
├── .github/workflows/
│   └── terraform.yml             # Infra CI/CD (fmt, validate, plan, apply)
├── bootstrap/                    # One-time remote state backend setup scripts
│   ├── bootstrap.ps1
│   └── bootstrap.sh
├── environments/                 # Environment-specific variable files
│   ├── dev/terraform.tfvars
│   ├── uat/terraform.tfvars
│   └── prod/terraform.tfvars
├── modules/
│   ├── resource_group/           # Resource Group (create or data lookup)
│   ├── networking/               # VNet, subnets, MySQL Private Endpoint & DNS
│   ├── acr/                      # Azure Container Registry
│   ├── mysql/                    # MySQL Flexible Server + database
│   ├── container_apps/           # Log Analytics, CAE, UAMI, server & client apps
│   └── keyvault/                 # RBAC Key Vault + secrets
├── locals.tf
├── main.tf
├── variables.tf
├── outputs.tf
└── providers.tf
```

## Prerequisites

- Azure CLI (`az`) installed and logged in
- Terraform `>= 1.5.0`
- Sufficient Azure subscription permissions (`Contributor` + `User Access Administrator` or `Owner` for RBAC role assignments)

## First-Time Setup

### 1. Bootstrap the Terraform state backend

**Windows (PowerShell):**
```powershell
.\bootstrap\bootstrap.ps1
```

**Linux/Mac:**
```bash
bash bootstrap/bootstrap.sh
```

The script creates a dedicated resource group and storage account for Terraform remote state (`backend "azurerm" {}` in `providers.tf`).

### 2. Initialize Terraform

```bash
terraform init \
  -backend-config="resource_group_name=<tfstate-rg>" \
  -backend-config="storage_account_name=<tfstate-storage-account>" \
  -backend-config="container_name=tfstate" \
  -backend-config="key=dev.terraform.tfstate"
```

### 3. Plan and Apply

Pass the target environment's `.tfvars` file (`dev`, `uat`, or `prod`):

```bash
terraform plan -var-file="environments/dev/terraform.tfvars"
terraform apply -var-file="environments/dev/terraform.tfvars"
```

Sensitive application variables (`jwt_secret`, `groq_api_key`, `smtp_password`, `admin_password`) are omitted from `.tfvars` and should be supplied via `-var` flags or `TF_VAR_*` environment variables in CI/CD.

## Changing the Region or Sizing

Edit the corresponding file under `environments/<env>/terraform.tfvars`:

```hcl
location = "eastus"
```

Then run `terraform apply -var-file="environments/<env>/terraform.tfvars"`.

## Useful Commands

```bash
# Check formatting across all files
terraform fmt -check -recursive

# See all outputs (URLs, ACR server, Key Vault URI, etc.)
terraform output

# Get the live client URL
terraform output -raw client_url

# Destroy all environment resources (remote state backend is unaffected)
terraform destroy -var-file="environments/dev/terraform.tfvars"
```
