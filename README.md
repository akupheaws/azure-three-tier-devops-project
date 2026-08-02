<div align="center">

# Wanderly

## Azure Travel Itinerary Planner with Terraform and GitHub Actions

A full stack three tier application that allows users to create trips, organize activities, and manage travel itineraries through a responsive web interface.

[![Terraform](https://img.shields.io/badge/Terraform-1.15.8-7B42BC?logo=terraform&logoColor=white)](https://www.terraform.io/)
[![Microsoft Azure](https://img.shields.io/badge/Microsoft_Azure-Cloud_Platform-0078D4?logo=microsoftazure&logoColor=white)](https://azure.microsoft.com/)
[![GitHub Actions](https://img.shields.io/badge/GitHub_Actions-OIDC_CI%2FCD-2088FF?logo=githubactions&logoColor=white)](https://github.com/features/actions)
[![React](https://img.shields.io/badge/React-Vite-61DAFB?logo=react&logoColor=0B132B)](https://react.dev/)
[![Node.js](https://img.shields.io/badge/Node.js-Express-339933?logo=nodedotjs&logoColor=white)](https://nodejs.org/)
[![Azure SQL](https://img.shields.io/badge/Azure_SQL-Relational_Data-0078D4?logo=microsoftsqlserver&logoColor=white)](https://azure.microsoft.com/products/azure-sql/database)

[Live Frontend](https://black-stone-0b4d6e810.7.azurestaticapps.net/) · [API Health](https://travel-planner-rg-api-acbdfzfahhahaja7.centralus-01.azurewebsites.net/health) · [Medium Article](https://medium.com/@akupheaws/deploy-a-3-tier-web-app-on-azure-with-app-service-and-azure-sql-e3c89fbc8175)

**Designed and implemented by Dieudonne Akuphe**

</div>

## Project Summary

Wanderly demonstrates the complete delivery of a cloud native three tier application on Microsoft Azure. The React frontend is hosted on Azure Static Web Apps. The Node.js and Express API runs on Azure App Service. Azure SQL Database stores trips and activities.

The repository contains reusable Terraform modules for infrastructure provisioning and two clearly separated GitHub Actions workflows. The infrastructure workflow creates and manages the Azure platform. The application workflow applies the database schema, deploys the backend, builds the frontend with the provisioned API address, deploys the frontend, and validates the completed system.

This implementation demonstrates practical experience in cloud architecture, infrastructure as code, CI/CD, OpenID Connect authentication, managed identity, secret management, database automation, application observability, and deployment validation.

## Application Experience

<img src="docs/images/wanderly-dashboard.png" alt="Wanderly dashboard" width="100%" />

Users can create trips, review saved destinations, add activities to each trip, and remove trips or activities from a responsive interface.

## Architecture

<img src="docs/images/azure-architecture.png" alt="Azure architecture for Wanderly" width="100%" />

### Request and Deployment Flow

1. A developer pushes source code or Terraform changes to GitHub.
2. The infrastructure workflow authenticates to Azure through OpenID Connect and provisions the Azure resources with Terraform.
3. Terraform stores remote state in a private Azure Blob container.
4. The application workflow reads the Terraform outputs from remote state.
5. The workflow temporarily allows the GitHub runner to reach Azure SQL and applies the idempotent schema.
6. The Node.js API is packaged and deployed to Azure App Service.
7. The React application is built with the Terraform managed backend URL and deployed to Azure Static Web Apps.
8. Users access the frontend over HTTPS.
9. The frontend sends API requests to App Service.
10. App Service reads and writes trip and activity data in Azure SQL Database.

## Azure Resources Provisioned by Terraform

| Resource | Purpose |
| --- | --- |
| Azure Resource Group | Logical boundary for the application resources |
| Azure Static Web Apps | Hosts the React and Tailwind frontend |
| Azure App Service Plan | Provides Linux compute for the backend API |
| Azure Linux Web App | Hosts the Node.js and Express API |
| Azure SQL Server | Provides the logical SQL server endpoint |
| Azure SQL Database | Stores trip and activity records |
| Azure Key Vault | Stores the generated SQL administrator password |
| User Assigned Managed Identity | Allows App Service to resolve the Key Vault reference |
| Application Insights | Captures backend telemetry and diagnostics |
| Log Analytics Workspace | Stores centralized monitoring data |
| Azure Storage Account | Stores Terraform remote state |
| Private Blob Container | Isolates the Terraform state file |

## Terraform Module Design

```text
terraform/
├── bootstrap/
│   ├── main.tf
│   ├── outputs.tf
│   ├── providers.tf
│   ├── variables.tf
│   └── versions.tf
├── environments/
│   └── dev/
│       ├── backend.tf
│       ├── main.tf
│       ├── outputs.tf
│       ├── providers.tf
│       ├── variables.tf
│       └── versions.tf
└── modules/
    ├── app-service/
    ├── key-vault/
    ├── monitoring/
    ├── resource-group/
    ├── sql-database/
    └── static-web-app/
```

Each module owns one infrastructure responsibility and exposes only the outputs required by the environment composition. Global Azure names receive a stable random suffix so independent deployments do not collide.

## GitHub Actions Design

The repository contains exactly two deployment workflows.

### 01 Terraform Infrastructure

File: `.github/workflows/infrastructure.yml`

This workflow performs:

1. Terraform formatting normalization
2. Provider initialization
3. Terraform validation
4. Remote state initialization through Microsoft Entra authentication
5. Terraform planning
6. Infrastructure creation or update
7. Optional infrastructure destruction through a manual run
8. Publication of the frontend, backend, and SQL endpoints to the workflow summary

Pull requests run validation only. A push to `main` that changes Terraform files creates and applies a reviewed plan. The `infrastructure` GitHub environment can be configured with required reviewers for controlled deployment approval.

### 02 Application Deployment

File: `.github/workflows/application-deployment.yml`

This workflow performs:

1. Backend syntax and dependency validation
2. Frontend production build validation
3. Azure authentication through OpenID Connect
4. Terraform output discovery from remote state
5. Secure retrieval of the database password from Azure Key Vault
6. Creation of a temporary SQL firewall rule for the GitHub runner
7. Idempotent database schema deployment
8. Removal of the temporary firewall rule
9. Backend package creation and App Service deployment
10. Frontend build using the Terraform generated API URL
11. Azure Static Web Apps deployment
12. Backend health, API, and frontend smoke tests

<img src="docs/images/github-actions-deployment.png" alt="Successful GitHub Actions deployment" width="100%" />

## Security and Reliability Controls

1. GitHub Actions uses OpenID Connect instead of a stored Azure client secret.
2. Terraform generates the SQL administrator password.
3. The generated password is stored in Azure Key Vault.
4. App Service uses a user assigned managed identity to resolve the Key Vault secret reference.
5. Terraform remote state uses Microsoft Entra authorization and a private Blob container.
6. Azure App Service accepts HTTPS traffic and enforces TLS 1.2.
7. Azure SQL enforces TLS 1.2.
8. The frontend origin is injected into the backend CORS configuration.
9. Database queries use typed parameters through the `mssql` package.
10. The database schema includes a foreign key, cascading deletes, date validation, and indexes.
11. A temporary SQL firewall rule is removed even when schema deployment fails.
12. Health and smoke tests stop the deployment when the application is unavailable.

## Repository Structure

```text
.
├── .github/
│   └── workflows/
│       ├── infrastructure.yml
│       └── application-deployment.yml
├── backend/
│   ├── config/
│   ├── controllers/
│   ├── database/
│   ├── routes/
│   ├── scripts/
│   │   └── apply-schema.js
│   ├── app.js
│   ├── server.js
│   └── package.json
├── frontend/
│   ├── src/
│   ├── package.json
│   └── vite.config.js
├── scripts/
│   └── setup-github-oidc.sh
├── terraform/
│   ├── bootstrap/
│   ├── environments/
│   └── modules/
├── docs/
│   ├── images/
│   └── TERRAFORM_DEPLOYMENT.md
└── README.md
```

## One Time Azure and GitHub Setup

### Prerequisites

1. Azure CLI
2. Terraform
3. Node.js and npm
4. An Azure subscription
5. A GitHub repository where you can create secrets, variables, and environments
6. Azure permissions to create an Entra application, assign roles, and provision resources

### Create the GitHub OpenID Connect Trust

```bash
az login
az account set --subscription YOUR_SUBSCRIPTION_ID
chmod +x scripts/setup-github-oidc.sh
bash scripts/setup-github-oidc.sh
```

The script prints the values that must be configured in GitHub.

### GitHub Repository Secrets

```text
AZURE_CLIENT_ID
AZURE_TENANT_ID
AZURE_SUBSCRIPTION_ID
```

### GitHub Repository Variables

```text
AZURE_PRINCIPAL_OBJECT_ID
TFSTATE_RESOURCE_GROUP
TFSTATE_STORAGE_ACCOUNT
TFSTATE_CONTAINER
TFSTATE_KEY
```

### GitHub Environments

Create these environments:

```text
infrastructure
production
```

### Bootstrap Terraform Remote State

```bash
cd terraform/bootstrap
cp terraform.tfvars.example terraform.tfvars
```

Update `terraform.tfvars`, then run:

```bash
terraform init
terraform plan
terraform apply
terraform output
```

Copy the output values into the matching GitHub repository variables.

## Deployment Order

1. Push the repository to GitHub.
2. Run `01 Terraform Infrastructure` with the `apply` operation.
3. Confirm that Terraform successfully created the Azure resources.
4. Run `02 Application Deployment`.
5. Open the frontend URL published in the workflow summary.
6. Test trip creation, activity creation, activity deletion, and trip deletion.

A complete setup guide is available in [`docs/TERRAFORM_DEPLOYMENT.md`](docs/TERRAFORM_DEPLOYMENT.md).

## Local Development

### Backend

```bash
cd backend
npm install
cp .env.example .env
npm run db:migrate
npm run dev
```

The backend listens on `http://localhost:5000`.

### Frontend

```bash
cd frontend
npm install
cp .env.example .env
npm run dev
```

The Vite development server is normally available at `http://localhost:5173`.

## REST API

| Method | Endpoint | Purpose |
| --- | --- | --- |
| `GET` | `/health` | Returns API health and a timestamp |
| `GET` | `/trips` | Retrieves all trips |
| `POST` | `/trips` | Creates a trip |
| `DELETE` | `/trips/:id` | Deletes a trip and its activities |
| `GET` | `/trips/:tripId/activities` | Retrieves activities for a trip |
| `POST` | `/trips/:tripId/activities` | Creates an activity for a trip |
| `DELETE` | `/activities/:id` | Deletes an activity |

## Data Model

```mermaid
erDiagram
    TRIPS ||--o{ ACTIVITIES : contains

    TRIPS {
        int id PK
        nvarchar destination
        date startDate
        date endDate
        datetime createdAt
    }

    ACTIVITIES {
        int id PK
        int tripId FK
        nvarchar title
        date activityDate
        nvarchar notes
        datetime createdAt
    }
```

## Product Detail

<img src="docs/images/wanderly-trip-details.png" alt="Wanderly trip details" width="100%" />

## Engineering Outcomes

This project shows the ability to translate a business requirement into a structured Azure platform, automate infrastructure through reusable Terraform modules, separate infrastructure delivery from application delivery, secure CI/CD access through federated identity, manage runtime secrets outside source control, automate relational schema deployment, and validate the final application across all three tiers.

## Author

**Dieudonne Akuphe**

Cloud, DevOps, Site Reliability, and DevSecOps Engineer
