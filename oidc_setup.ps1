# Azure OIDC Setup for GitHub Actions using Service Principal
# Prerequisites:
#   - Azure CLI installed
#   - az login completed
#   - Owner or User Access Administrator at subscription scope

$ErrorActionPreference = "Stop"

# ==============================
# Configuration
# ==============================

$GITHUB_ORG  = "Manikanta1656"
$GITHUB_REPO = "Terraform-CI-CD"
$AZURE_SUBSCRIPTION_ID = "2d86a098-5875-4596-a1ce-e2d30b929833"
$TENANT_ID = (az account show --query tenantId -o tsv).Trim()
$SP_NAME = "terraform-github-actions"

Write-Host "===== Azure OIDC Setup for GitHub Actions ====="
Write-Host "Organization: $GITHUB_ORG"
Write-Host "Repository: $GITHUB_REPO"
Write-Host "Subscription ID: $AZURE_SUBSCRIPTION_ID"
Write-Host "Tenant ID: $TENANT_ID"
Write-Host ""

# ==============================
# Step 1: Check/Create SP
# ==============================

Write-Host "Step 1: Creating/Checking Service Principal..."

$SP_APP_ID = az ad sp list `
    --filter "displayName eq '$SP_NAME'" `
    --query "[0].appId" `
    -o tsv 2>$null

if ([string]::IsNullOrWhiteSpace($SP_APP_ID)) {

    Write-Host "Creating new Service Principal: $SP_NAME"

    $response = az ad sp create-for-rbac `
        --name $SP_NAME `
        --role Contributor `
        --scopes "/subscriptions/$AZURE_SUBSCRIPTION_ID" `
        --output json | ConvertFrom-Json

    $SP_APP_ID = $response.appId
    Write-Host "Service Principal created with App ID: $SP_APP_ID"

} else {

    Write-Host "Service Principal already exists with App ID: $SP_APP_ID"
}

# ==============================
# Step 2: Get Object ID
# ==============================

Write-Host ""
Write-Host "Step 2: Retrieving Service Principal details..."

$SP_OBJECT_ID = az ad sp show `
    --id $SP_APP_ID `
    --query id `
    -o tsv

Write-Host "Service Principal Object ID: $SP_OBJECT_ID"

# ==============================
# Step 3: Federated Credential Function
# ==============================

function Create-FederatedCredential {
    param (
        [string]$CredentialName,
        [string]$Subject
    )

    Write-Host "Creating federated credential: $CredentialName"
    Write-Host "  Subject: $Subject"

    $body = @{
        name        = $CredentialName
        issuer      = "https://token.actions.githubusercontent.com"
        subject     = $Subject
        description = "GitHub Actions OIDC credential for $Subject"
        audiences   = @("api://AzureADTokenExchange")
    } | ConvertTo-Json -Depth 5

    try {
        az ad app federated-credential create `
            --id $SP_APP_ID `
            --parameters $body | Out-Null

        Write-Host "  ✓ Created successfully"
    }
    catch {
        Write-Host "  ⚠ Credential already exists or error occurred"
    }
}

# ==============================
# Step 4: Create Credentials
# ==============================

Write-Host ""
Write-Host "Step 4: Creating federated credentials for main branch..."

$SUBJECT_MAIN = "repo:$GITHUB_ORG/$GITHUB_REPO:ref:refs/heads/main"
Create-FederatedCredential -CredentialName "github-main-federated" -Subject $SUBJECT_MAIN

$SUBJECT_PR = "repo:$GITHUB_ORG/$GITHUB_REPO:pull_request"
Create-FederatedCredential -CredentialName "github-pr-federated" -Subject $SUBJECT_PR

# ==============================
# Step 5: Verify
# ==============================

Write-Host ""
Write-Host "Step 5: Verifying federated credentials..."

az ad app federated-credential list `
    --id $SP_APP_ID `
    --query "[].{name: name, subject: subject}" `
    -o table

# ==============================
# Output Secrets
# ==============================

Write-Host ""
Write-Host "===== OIDC Setup Complete ====="
Write-Host ""
Write-Host "AZURE_CLIENT_ID:"
Write-Host "  $SP_APP_ID"
Write-Host ""
Write-Host "AZURE_TENANT_ID:"
Write-Host "  $TENANT_ID"
Write-Host ""
Write-Host "AZURE_SUBSCRIPTION_ID:"
Write-Host "  $AZURE_SUBSCRIPTION_ID"
Write-Host ""
Write-Host "Store these as GitHub Repository Secrets."