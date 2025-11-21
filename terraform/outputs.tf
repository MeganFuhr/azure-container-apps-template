# Outputs
output "project_name" {
  description = "Project name used for naming resources"
  value       = var.project_name
}

output "resource_group_name" {
  description = "Name of the resource group"
  value       = azurerm_resource_group.main.name
}

output "container_registry_login_server" {
  description = "Login server URL for the container registry"
  value       = azurerm_container_registry.acr.login_server
}

output "container_registry_name" {
  description = "Name of the container registry"
  value       = azurerm_container_registry.acr.name
}

output "frontend_url" {
  description = "Public URL of the frontend application"
  value       = "https://${azurerm_container_app.frontend.ingress[0].fqdn}"
}

output "backend_internal_url" {
  description = "Internal URL of the backend service"
  value       = "https://${azurerm_container_app.backend.ingress[0].fqdn}"
}

output "backend_url_env_var" {
  description = "BACKEND_URL value passed to frontend"
  value       = azurerm_container_app.backend.ingress[0].fqdn
}

output "container_app_environment_id" {
  description = "ID of the Container Apps Environment"
  value       = azurerm_container_app_environment.main.id
}
