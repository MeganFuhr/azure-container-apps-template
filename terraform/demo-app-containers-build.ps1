# PowerShell script to build and push backend/frontend images to Azure Container Registry, with Terraform steps
# Usage: Run from the terraform directory
# Example: .\demo-app-containers-build.ps1

# Login to Azure
Write-Host "Logging into Azure..." -ForegroundColor Cyan
# Get tenant ID from terraform.tfvars
$tenantId = Select-String -Path "./terraform.tfvars" -Pattern 'subscription_id\s*=\s*"(.*?)"' | ForEach-Object {
    $subscriptionId = $_.Matches[0].Groups[1].Value
    # Get tenant ID from the subscription
    (az account show --subscription $subscriptionId --query "tenantId" -o tsv)
}
# Use device code flow or add --tenant parameter if you have authentication issues
# az login --use-device-code
if ($tenantId) {
    az login --tenant $tenantId
} else {
    az login
}

# Running terraform init
Write-Host "`nInitializing Terraform..." -ForegroundColor Cyan
terraform init

# Clean up any existing resources to avoid conflicts
Write-Host "`nCleaning up existing Terraform state..." -ForegroundColor Yellow
terraform destroy -auto-approve

# Run Terraform to create infrastructure needed before container apps
Write-Host "`nCreating Resource Group and Container Registry..." -ForegroundColor Cyan
terraform plan -target="azurerm_resource_group.main" -target="azurerm_container_registry.acr" -out="acr.tfplan"
terraform apply "acr.tfplan"

# Wait a moment for ACR to be fully ready
Start-Sleep -Seconds 10

# Get values from terraform.tfvars and Terraform output
$projectName = Select-String -Path "./terraform.tfvars" -Pattern 'project_name\s*=\s*"(.*?)"' | ForEach-Object {
    $_.Matches[0].Groups[1].Value
}
$acrName = terraform output -raw container_registry_name
$imageTag = "latest"  # Change as needed

# Create image names from project name
$backendImageName = "${projectName}_backend"
$frontendImageName = "${projectName}_frontend"

Write-Host "`nUsing ACR: $acrName with tag: $imageTag" -ForegroundColor Green
Write-Host "Backend image: $backendImageName" -ForegroundColor Green
Write-Host "Frontend image: $frontendImageName" -ForegroundColor Green

# Get ACR login server
$acrLoginServer = (az acr show --name $acrName --query "loginServer" -o tsv)
Write-Host "ACR Login Server: $acrLoginServer" -ForegroundColor Green

# Login to ACR
Write-Host "`nLogging into Azure Container Registry..." -ForegroundColor Cyan
az acr login --name $acrName

# Build backend image
Write-Host "`nBuilding backend image..." -ForegroundColor Cyan
docker build -t "$acrLoginServer/${backendImageName}:$imageTag" "../backend"

# Push backend image
Write-Host "Pushing backend image..." -ForegroundColor Cyan
docker push "$acrLoginServer/${backendImageName}:$imageTag"

# Build frontend image
Write-Host "`nBuilding frontend image..." -ForegroundColor Cyan
docker build -t "$acrLoginServer/${frontendImageName}:$imageTag" "../frontend"

# Push frontend image
Write-Host "Pushing frontend image..." -ForegroundColor Cyan
docker push "$acrLoginServer/${frontendImageName}:$imageTag"

Write-Host "`nImages successfully built and pushed to $acrLoginServer" -ForegroundColor Green

# Verify images exist
Write-Host "`nVerifying images in ACR..." -ForegroundColor Cyan
az acr repository show --name $acrName --repository ${backendImageName}_backend
az acr repository show --name $acrName --repository ${frontendImageName}_frontend

# Run Terraform to create the rest of the resources
Write-Host "`nDeploying Container Apps Environment and Applications..." -ForegroundColor Cyan
terraform apply -auto-approve

# Get frontend URL
Write-Host "`n================================" -ForegroundColor Green
Write-Host "Deployment Complete!" -ForegroundColor Green
Write-Host "================================" -ForegroundColor Green
$frontendUrl = terraform output -raw frontend_url
Write-Host "`nFrontend URL: $frontendUrl" -ForegroundColor Yellow
Write-Host "`nYou can access your application at the URL above." -ForegroundColor Cyan
