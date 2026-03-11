az group delete \
  --name terraform-dev-backend-rg \
  --yes
# Note: Deleting the storage account will automatically delete all containers within it.
az group delete \
  --name terraform-test-backend-rg \
  --yes
# Note: Deleting the storage account will automatically delete all containers within it.
az group delete \
  --name terraform-prod-backend-rg \
  --yes
# Note: Deleting the storage account will automatically delete all containers within it.