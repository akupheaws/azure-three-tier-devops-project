# Terraform and GitHub Actions Deployment Guide

## Architecture implemented

This implementation preserves the original three tier architecture and changes only the provisioning and delivery process.

| Layer | Technology | Azure service |
| --- | --- | --- |
| Frontend | React and Tailwind CSS | Azure Static Web Apps |
| Backend | Node.js and Express | Azure Linux App Service |
| Data | Microsoft SQL Server schema | Azure SQL Database |
| Source control | GitHub repository | GitHub |
| Infrastructure automation | Terraform modules | GitHub Actions infrastructure workflow |
| Application delivery | GitHub Actions | Application deployment workflow |

Supporting resources include Azure Key Vault, a user assigned managed identity, Application Insights, Log Analytics, and a remote Terraform state storage account.

## Repository structure

```text
terraform/
├── bootstrap/
├── environments/
│   └── dev/
└── modules/
    ├── app-service/
    ├── key-vault/
    ├── monitoring/
    ├── resource-group/
    ├── sql-database/
    └── static-web-app/

.github/workflows/
├── infrastructure.yml
└── application-deployment.yml
```

## Workflow responsibilities

### Infrastructure workflow

The file `.github/workflows/infrastructure.yml` is responsible only for infrastructure.

It performs Terraform formatting normalization, initialization, validation, planning, provisioning, and optional destruction. Pull requests run safe validation without Azure credentials. Pushes to `main` apply infrastructure changes. Manual runs support `plan`, `apply`, and `destroy`.

### Application deployment workflow

The file `.github/workflows/application-deployment.yml` is responsible only for application delivery.

It validates the Node.js and React projects, reads the Terraform outputs from remote state, applies the idempotent database schema, deploys the backend API, builds the frontend with the Terraform generated API address, deploys the frontend, and performs smoke tests.

## One time setup

### 1. Sign in to Azure

```bash
az login
az account set --subscription YOUR_SUBSCRIPTION_ID
```

### 2. Create GitHub OpenID Connect trust

From the repository root:

```bash
chmod +x scripts/setup-github-oidc.sh
bash scripts/setup-github-oidc.sh
```

The script creates a Microsoft Entra application, its service principal, federated credentials for the GitHub `infrastructure` and `production` environments, and a Contributor role assignment at subscription scope.

Record the values printed by the script.

### 3. Create remote Terraform state storage

```bash
cd terraform/bootstrap
cp terraform.tfvars.example terraform.tfvars
```

Update `terraform.tfvars` with your Azure subscription ID and the `AZURE_PRINCIPAL_OBJECT_ID` printed by the OIDC setup script.

```bash
terraform init
terraform plan
terraform apply
terraform output
```

### 4. Configure the GitHub repository

Create the following repository secrets:

```text
AZURE_CLIENT_ID
AZURE_TENANT_ID
AZURE_SUBSCRIPTION_ID
```

Create the following repository variables:

```text
AZURE_PRINCIPAL_OBJECT_ID
TFSTATE_RESOURCE_GROUP
TFSTATE_STORAGE_ACCOUNT
TFSTATE_CONTAINER
TFSTATE_KEY
```

The state values are returned by `terraform output` in the bootstrap folder. Use this state key:

```text
travel-planner/dev.tfstate
```

Create these GitHub environments:

```text
infrastructure
production
```

Add required reviewers to either environment when deployment approval is desired.

## First deployment

1. Push the Terraform modules and infrastructure workflow to `main`.
2. Open GitHub Actions and run `01 Terraform Infrastructure` with the `apply` operation.
3. Wait until the Azure resources are provisioned.
4. Run `02 Application Deployment`.
5. Open the frontend and backend URLs shown in the workflow summary.

## Local Terraform deployment

```bash
cd terraform/environments/dev

terraform init \
  -backend-config="resource_group_name=YOUR_TFSTATE_RESOURCE_GROUP" \
  -backend-config="storage_account_name=YOUR_TFSTATE_STORAGE_ACCOUNT" \
  -backend-config="container_name=tfstate" \
  -backend-config="key=travel-planner/dev.tfstate" \
  -backend-config="use_azuread_auth=true"

cp dev.tfvars.example dev.tfvars
terraform plan -var-file=dev.tfvars
terraform apply -var-file=dev.tfvars
```

## Security design

1. GitHub Actions authenticates to Azure through OpenID Connect and does not store an Azure client secret.
2. Terraform generates the SQL administrator password.
3. The password is stored in Azure Key Vault.
4. Azure App Service resolves the Key Vault reference through a user assigned managed identity.
5. Terraform state is stored in a private Blob container with versioning and retention enabled.
6. Azure App Service accepts HTTPS traffic only and enforces TLS 1.2.
7. Azure SQL enforces TLS 1.2.
8. The application workflow creates a temporary SQL firewall rule for the GitHub runner and removes it after the schema is applied.

## Important state warning

Terraform state contains sensitive infrastructure values, including the generated SQL administrator password. Keep the state container private, use Microsoft Entra authorization, and limit access to the identities that require it.

## Cost profile

The development defaults use Azure Static Web Apps Free, App Service B1, Azure SQL Basic, Key Vault Standard, Application Insights, and Log Analytics. Review Azure pricing before applying the configuration.

## Existing manually created resources

The Terraform configuration creates a new resource group named `travel-planner-dev-rg` by default. This avoids colliding with manually created resources in `travel-planner-rg`.

To manage existing resources instead, change the resource names to match the existing Azure resources and import each resource into Terraform state before applying.

## Version baseline

This implementation is configured with the following version baseline:

```text
Terraform CLI: 1.15.8
AzureRM provider: 4.81.x
Random provider: 3.7.x
Node.js runtime: 24 LTS
```

The workflow references the current major releases of the official checkout, Node setup, Terraform setup, Azure login, Azure App Service deployment, and Azure Static Web Apps deployment actions.

## Validation performed before packaging

The repository was checked for valid YAML structure, JSON syntax, Bash syntax, backend JavaScript syntax, frontend JSX parsing, balanced Terraform configuration structures, and exposed credentials.

A complete `terraform init` and provider backed `terraform validate` is intentionally repeated in the infrastructure workflow because provider downloads and Azure authentication are available in GitHub Actions. Run the infrastructure workflow validation job before approving the first apply.
