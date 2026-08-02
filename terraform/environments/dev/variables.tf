variable "subscription_id" {
  description = "Azure subscription ID used for the deployment."
  type        = string
}

variable "github_actions_principal_object_id" {
  description = "Object ID of the GitHub Actions service principal."
  type        = string
}

variable "terraform_principal_object_id" {
  description = "Object ID of the administrator who runs Terraform locally."
  type        = string
}

variable "project_name" {
  description = "Short project name used in Azure resource naming."
  type        = string
  default     = "travel-planner"

  validation {
    condition     = can(regex("^[a-z0-9-]{3,24}$", var.project_name))
    error_message = "project_name must contain 3 to 24 lowercase letters, numbers, or hyphens."
  }
}

variable "environment" {
  description = "Deployment environment name."
  type        = string
  default     = "dev"
}

variable "location" {
  description = "Primary Azure region for App Service, Azure SQL, Key Vault, and monitoring."
  type        = string
  default     = "centralus"
}

variable "static_web_app_location" {
  description = "Azure Static Web Apps region."
  type        = string
  default     = "centralus"
}

variable "resource_group_name" {
  description = "Resource group containing the application resources."
  type        = string
  default     = "travel-planner-dev-rg"
}

variable "sql_database_name" {
  description = "Azure SQL Database name."
  type        = string
  default     = "TravelPlannerDB"
}

variable "sql_administrator_login" {
  description = "Azure SQL administrator login."
  type        = string
  default     = "sqladmin"
}

variable "sql_database_sku" {
  description = "Azure SQL Database SKU."
  type        = string
  default     = "Basic"
}

variable "sql_database_max_size_gb" {
  description = "Maximum Azure SQL Database size in GB."
  type        = number
  default     = 2
}

variable "sql_client_ip_address" {
  description = "Optional public administrator IP address allowed through the Azure SQL firewall."
  type        = string
  default     = null
  nullable    = true
}

variable "app_service_sku" {
  description = "Azure App Service plan SKU for the backend."
  type        = string
  default     = "B1"
}

variable "node_version" {
  description = "Node.js runtime configured on Azure App Service."
  type        = string
  default     = "24-lts"
}

variable "static_web_app_sku" {
  description = "Azure Static Web Apps SKU."
  type        = string
  default     = "Free"
}

variable "key_vault_purge_protection_enabled" {
  description = "Enable Key Vault purge protection."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Additional tags applied to supported Azure resources."
  type        = map(string)
  default     = {}
}

