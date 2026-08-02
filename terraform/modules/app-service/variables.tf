variable "service_plan_name" {
  description = "Azure App Service plan name."
  type        = string
}

variable "web_app_name" {
  description = "Globally unique backend Web App name."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "sku_name" {
  description = "Linux App Service plan SKU."
  type        = string
  default     = "B1"
}

variable "node_version" {
  description = "Node.js runtime configured on Azure App Service."
  type        = string
  default     = "24-lts"
}

variable "managed_identity_id" {
  description = "User assigned managed identity resource ID used by the backend."
  type        = string
}

variable "db_server" {
  description = "Azure SQL server fully qualified domain name."
  type        = string
}

variable "db_name" {
  description = "Azure SQL database name."
  type        = string
}

variable "db_user" {
  description = "Azure SQL administrator login."
  type        = string
}

variable "db_password_secret_uri" {
  description = "Versionless Key Vault secret URI containing the database password."
  type        = string
  sensitive   = true
}

variable "allowed_origin" {
  description = "Allowed browser origin for backend CORS."
  type        = string
}

variable "application_insights_connection_string" {
  description = "Application Insights connection string."
  type        = string
  sensitive   = true
}

variable "tags" {
  description = "Tags applied to App Service resources."
  type        = map(string)
  default     = {}
}
