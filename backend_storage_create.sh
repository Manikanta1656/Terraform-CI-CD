az group create \
  --resource-group terraform-dev-backend-rg \
  --location centralindia

az storage account create \
  --name terraformbackenddev1456 \
  --resource-group terraform-dev-backend-rg \
  --location centralindia \
  --sku Standard_LRS \
  --kind StorageV2

az storage container create \
  --name tfstate \
  --account-name terraformbackenddev1456

az group create \
  --resource-group terraform-test-backend-rg \
  --location centralindia

az storage account create \
  --name terraformbackendtest1456 \
  --resource-group terraform-test-backend-rg \
  --location centralindia \
  --sku Standard_LRS \
  --kind StorageV2

az storage container create \
  --name tfstate \
  --account-name terraformbackendtest1456

az group create \
  --resource-group terraform-prod-backend-rg \
  --location centralindia

az storage account create \
  --name terraformbackendprod1456 \
  --resource-group terraform-prod-backend-rg \
  --location centralindia \
  --sku Standard_LRS \
  --kind StorageV2

az storage container create \
  --name tfstate \
  --account-name terraformbackendprod1456