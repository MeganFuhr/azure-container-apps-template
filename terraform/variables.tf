variable "project_name" {
  description = "Name of the project, used as prefix for resources"
  type        = string
  default     = "myapp"
}

variable "subscription_id" {
  description = "Azure Subscription ID"
  type        = string
}

variable "location" {
  description = "Azure region for all resources"
  type        = string
  default     = "eastus"
}

variable "backend_image_tag" {
  description = "Docker image tag for the backend container"
  type        = string
  default     = "latest"
}

variable "frontend_image_tag" {
  description = "Docker image tag for the frontend container"
  type        = string
  default     = "latest"
}

variable "backend_min_replicas" {
  description = "Minimum number of backend container replicas"
  type        = number
  default     = 1
}

variable "backend_max_replicas" {
  description = "Maximum number of backend container replicas"
  type        = number
  default     = 3
}

variable "frontend_min_replicas" {
  description = "Minimum number of frontend container replicas"
  type        = number
  default     = 1
}

variable "frontend_max_replicas" {
  description = "Maximum number of frontend container replicas"
  type        = number
  default     = 5
}
