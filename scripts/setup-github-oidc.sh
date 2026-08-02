#!/usr/bin/env bash
set -euo pipefail

for command in az; do
  if ! command -v "${command}" >/dev/null 2>&1; then
    echo "Required command not found: ${command}" >&2
    exit 1
  fi
done

GITHUB_OWNER="${GITHUB_OWNER:-akupheaws}"
GITHUB_REPOSITORY="${GITHUB_REPOSITORY:-travel-planner-app}"
AZURE_APP_NAME="${AZURE_APP_NAME:-github-travel-planner-oidc}"
SUBSCRIPTION_ID="${AZURE_SUBSCRIPTION_ID:-$(az account show --query id --output tsv)}"
TENANT_ID="$(az account show --query tenantId --output tsv)"
SUBSCRIPTION_SCOPE="/subscriptions/${SUBSCRIPTION_ID}"

APP_OBJECT_ID=$(az ad app list \
  --display-name "${AZURE_APP_NAME}" \
  --query "[0].id" \
  --output tsv)

if [[ -z "${APP_OBJECT_ID}" ]]; then
  APP_OBJECT_ID=$(az ad app create \
    --display-name "${AZURE_APP_NAME}" \
    --query id \
    --output tsv)
fi

CLIENT_ID=$(az ad app show \
  --id "${APP_OBJECT_ID}" \
  --query appId \
  --output tsv)

SP_OBJECT_ID=$(az ad sp list \
  --filter "appId eq '${CLIENT_ID}'" \
  --query "[0].id" \
  --output tsv)

if [[ -z "${SP_OBJECT_ID}" ]]; then
  SP_OBJECT_ID=$(az ad sp create \
    --id "${CLIENT_ID}" \
    --query id \
    --output tsv)
fi

ROLE_ASSIGNMENT_COUNT=$(az role assignment list \
  --assignee "${SP_OBJECT_ID}" \
  --scope "${SUBSCRIPTION_SCOPE}" \
  --role Contributor \
  --query "length(@)" \
  --output tsv)

if [[ "${ROLE_ASSIGNMENT_COUNT}" == "0" ]]; then
  az role assignment create \
    --assignee-object-id "${SP_OBJECT_ID}" \
    --assignee-principal-type ServicePrincipal \
    --role Contributor \
    --scope "${SUBSCRIPTION_SCOPE}" \
    --output none
fi

TMP_DIR=$(mktemp -d)
trap 'rm -rf "${TMP_DIR}"' EXIT

for environment in infrastructure production; do
  credential_name="github-${environment}"

  cat > "${TMP_DIR}/${environment}.json" <<JSON
{
  "name": "${credential_name}",
  "issuer": "https://token.actions.githubusercontent.com",
  "subject": "repo:${GITHUB_OWNER}/${GITHUB_REPOSITORY}:environment:${environment}",
  "description": "GitHub Actions ${environment} environment",
  "audiences": ["api://AzureADTokenExchange"]
}
JSON

  existing=$(az ad app federated-credential list \
    --id "${APP_OBJECT_ID}" \
    --query "[?name=='${credential_name}'].id | [0]" \
    --output tsv)

  if [[ -z "${existing}" ]]; then
    az ad app federated-credential create \
      --id "${APP_OBJECT_ID}" \
      --parameters "${TMP_DIR}/${environment}.json" \
      --output none
  fi
done

cat <<OUTPUT
GitHub OpenID Connect configuration completed.

Add these values as GitHub repository secrets:
AZURE_CLIENT_ID=${CLIENT_ID}
AZURE_TENANT_ID=${TENANT_ID}
AZURE_SUBSCRIPTION_ID=${SUBSCRIPTION_ID}

Add this value as a GitHub repository variable:
AZURE_PRINCIPAL_OBJECT_ID=${SP_OBJECT_ID}

Create these GitHub environments before running the workflows:
infrastructure
production

Use AZURE_PRINCIPAL_OBJECT_ID in terraform/bootstrap/terraform.tfvars.
OUTPUT
