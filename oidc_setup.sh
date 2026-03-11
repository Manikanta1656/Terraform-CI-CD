#!/bin/bash

# Azure OIDC Setup for GitHub Actions using Service Principal
# This script configures federated credentials to enable keyless authentication
# Prerequisites: Azure CLI installed and authenticated, az login completed

set -e

# Configuration
GITHUB_ORG=""  # Replace with your GitHub organization/username
GITHUB_REPO=""  # Replace with your repository name
AZURE_SUBSCRIPTION_ID=""  # Replace with your Azure subscription ID
TENANT_ID=$(az account show --query tenantId -o tsv | xargs)
SP_NAME="terraform-github-actions"

echo "===== Azure OIDC Setup for GitHub Actions ====="
echo "Organization: $GITHUB_ORG"
echo "Repository: $GITHUB_REPO"
echo "Subscription ID: $AZURE_SUBSCRIPTION_ID"
echo "Tenant ID: $TENANT_ID"
echo ""

# Step 1: Check if service principal exists, create if not
echo "Step 1: Creating/Checking Service Principal..."
SP_APP_ID=$(az ad sp list --filter "displayName eq '$SP_NAME'" --query "[0].appId" -o tsv 2>/dev/null || echo "")

if [ -z "$SP_APP_ID" ]; then
    echo "Creating new Service Principal: $SP_NAME"
    RESPONSE=$(az ad sp create-for-rbac \
        --name "$SP_NAME" \
        --role "Contributor" \
        --scopes "/subscriptions/$AZURE_SUBSCRIPTION_ID" \
        --output json)
    
    SP_APP_ID=$(echo "$RESPONSE" | jq -r '.appId')
    echo "Service Principal created with App ID: $SP_APP_ID"
else
    echo "Service Principal already exists with App ID: $SP_APP_ID"
fi

# Get the object ID of the service principal for federated credential creation
echo ""
echo "Step 2: Retrieving Service Principal details..."
SP_OBJECT_ID=$(az ad sp show --id "$SP_APP_ID" --query id -o tsv)
echo "Service Principal Object ID: $SP_OBJECT_ID"

# Step 3: Configure federated credentials for GitHub OIDC
echo ""
echo "Step 3: Setting up federated credentials for Service Principal..."

# Function to create federated credential
create_federated_credential() {
    local credential_name=$1
    local subject=$2
    
    echo "Creating federated credential: $credential_name"
    echo "  Subject: $subject"
    
    az ad app federated-credential create \
        --id "$SP_APP_ID" \
        --parameters '{
            "name": "'$credential_name'",
            "issuer": "https://token.actions.githubusercontent.com",
            "subject": "'$subject'",
            "description": "GitHub Actions OIDC credential for '$subject'",
            "audiences": ["api://AzureADTokenExchange"]
        }' 2>/dev/null && echo "  ✓ Created successfully" || echo "  ⚠ Credential already exists or error occurred"
}

# Step 4: Create federated credentials for main branch
echo ""
echo "Step 4: Creating federated credentials for main branch..."

SUBJECT_MAIN="repo:${GITHUB_ORG}/${GITHUB_REPO}:ref:refs/heads/main"
create_federated_credential "github-main-federated" "$SUBJECT_MAIN"

# Create PR credential
SUBJECT_PR="repo:${GITHUB_ORG}/${GITHUB_REPO}:pull_request"
create_federated_credential "github-pr-federated" "$SUBJECT_PR"

# Step 5: Optional - Create environment-specific credentials
echo ""
echo "Step 5: Optional environment-specific federated credentials..."
echo "  Uncomment the following if you want per-environment access control:"
echo ""

SUBJECT_DEV="repo:${GITHUB_ORG}/${GITHUB_REPO}:environment:Development"
create_federated_credential "github-dev-env-federated" "$SUBJECT_DEV"

SUBJECT_TEST="repo:${GITHUB_ORG}/${GITHUB_REPO}:environment:Test"
create_federated_credential "github-test-env-federated" "$SUBJECT_TEST"

SUBJECT_PROD="repo:${GITHUB_ORG}/${GITHUB_REPO}:environment:Production"
create_federated_credential "github-prod-env-federated" "$SUBJECT_PROD"

# Step 6: Verify federated credentials
echo ""
echo "Step 6: Verifying federated credentials..."
echo "List of configured federated credentials:"
az ad app federated-credential list --id "$SP_APP_ID" --query "[].{name: name, subject: subject}" -o table

echo ""
echo "===== OIDC Setup Complete ====="
echo ""
echo "Save this information for GitHub Secrets:"
echo "============================================"
echo ""
echo "AZURE_CLIENT_ID:"
echo "  $SP_APP_ID"
echo ""
echo "AZURE_TENANT_ID:"
echo "  $TENANT_ID"
echo ""
echo "AZURE_SUBSCRIPTION_ID:"
echo "  $AZURE_SUBSCRIPTION_ID"
echo ""
echo "These values should be stored as GitHub Repository or Organization Secrets"
echo ""
echo "===== Next Steps ====="
echo ""
echo "1. Copy the three values above"
echo ""
echo "2. Go to GitHub Repository Settings:"
echo "   Settings → Secrets and variables → Actions → New repository secret"
echo ""
echo "3. Create three secrets:"
echo "   Name: AZURE_CLIENT_ID"
echo "   Value: $SP_APP_ID"
echo ""
echo "   Name: AZURE_TENANT_ID"
echo "   Value: $TENANT_ID"
echo ""
echo "   Name: AZURE_SUBSCRIPTION_ID"
echo "   Value: $AZURE_SUBSCRIPTION_ID"
echo ""
echo "4. Delete old AZURE_CREDENTIALS secret if it exists"
echo ""
echo "5. Push a change to trigger workflows and verify OIDC authentication"
echo ""
