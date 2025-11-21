terraform {
  required_version = ">= 1.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 4.52.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.7.2"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

# Generate random suffix for globally unique ACR name
resource "random_string" "acr_suffix" {
  length  = 8
  special = false
  upper   = false
}

# Resource Group
resource "azurerm_resource_group" "main" {
  name     = "${var.project_name}-rg"
  location = var.location
}

# Azure Container Registry (must be created first)
resource "azurerm_container_registry" "acr" {
  name                = "${replace(var.project_name, "-", "")}acr${random_string.acr_suffix.result}"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  sku                 = "Basic"
  admin_enabled       = true
}

# Container Apps Environment
resource "azurerm_container_app_environment" "main" {
  name                = "${var.project_name}-env"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
}

# Backend Container App
resource "azurerm_container_app" "backend" {
  name                         = "${var.project_name}-backend"
  container_app_environment_id = azurerm_container_app_environment.main.id
  resource_group_name          = azurerm_resource_group.main.name
  revision_mode                = "Single"

  template {
    container {
      name   = "${var.project_name}-backend"
      image  = "${azurerm_container_registry.acr.login_server}/${var.project_name}_backend:${var.backend_image_tag}"
      cpu    = 0.5
      memory = "1Gi"

      # ALLOW_ORIGINS will be updated after frontend is created
      env {
        name  = "ALLOW_ORIGINS"
        value = "http://localhost:5173"
      }
    }

    min_replicas = var.backend_min_replicas
    max_replicas = var.backend_max_replicas
  }

  ingress {
    external_enabled           = false # Internal only
    target_port                = 8000
    allow_insecure_connections = false # HTTPS only

    traffic_weight {
      latest_revision = true
      percentage      = 100
    }
  }

  registry {
    server               = azurerm_container_registry.acr.login_server
    username             = azurerm_container_registry.acr.admin_username
    password_secret_name = "acr-password"
  }

  secret {
    name  = "acr-password"
    value = azurerm_container_registry.acr.admin_password
  }
}

# Frontend Container App
resource "azurerm_container_app" "frontend" {
  name                         = "${var.project_name}-frontend"
  container_app_environment_id = azurerm_container_app_environment.main.id
  resource_group_name          = azurerm_resource_group.main.name
  revision_mode                = "Single"

  template {
    container {
      name   = "${var.project_name}-frontend"
      image  = "${azurerm_container_registry.acr.login_server}/${var.project_name}_frontend:${var.frontend_image_tag}"
      cpu    = 0.5
      memory = "1Gi"

      # CRITICAL: Set BACKEND_URL environment variable
      # This value is substituted into nginx.conf at container startup
      env {
        name  = "BACKEND_URL"
        value = azurerm_container_app.backend.ingress[0].fqdn
      }
    }

    min_replicas = var.frontend_min_replicas
    max_replicas = var.frontend_max_replicas
  }

  ingress {
    external_enabled           = true # Public access
    target_port                = 80
    allow_insecure_connections = false # HTTPS only

    traffic_weight {
      latest_revision = true
      percentage      = 100
    }
  }

  registry {
    server               = azurerm_container_registry.acr.login_server
    username             = azurerm_container_registry.acr.admin_username
    password_secret_name = "acr-password"
  }

  secret {
    name  = "acr-password"
    value = azurerm_container_registry.acr.admin_password
  }

  # Frontend depends on backend being created first
  depends_on = [azurerm_container_app.backend]
}

# Update backend with frontend URL for CORS (breaks circular dependency)
resource "null_resource" "update_backend_cors" {
  triggers = {
    frontend_fqdn = azurerm_container_app.frontend.ingress[0].fqdn
    backend_id    = azurerm_container_app.backend.id
  }

  provisioner "local-exec" {
    command = "az containerapp update --name ${var.project_name}-backend --resource-group ${azurerm_resource_group.main.name} --set-env-vars ALLOW_ORIGINS=https://${azurerm_container_app.frontend.ingress[0].fqdn}"
  }

  depends_on = [
    azurerm_container_app.backend,
    azurerm_container_app.frontend
  ]
}
