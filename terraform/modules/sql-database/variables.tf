variable "server_name" {
  description = "Globally unique Azure SQL logical server name."
  type        = string
}

variable "database_name" {
  description = "Azure SQL Database name."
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

variable "administrator_login" {
  description = "Azure SQL administrator login."
  type        = string
}

variable "database_sku_name" {
  description = "Azure SQL Database SKU."
  type        = string
  default     = "Basic"
}

variable "max_size_gb" {
  description = "Maximum database size in GB."
  type        = number
  default     = 2
}

variable "allow_azure_services" {
  description = "Allow Azure hosted services to reach the SQL logical server."
  type        = bool
  default     = true
}

variable "client_ip_address" {
  description = "Optional administrator public IP address allowed through the SQL firewall."
  type        = string
  default     = null
  nullable    = true
}

variable "tags" {
  description = "Tags applied to SQL resources."
  type        = map(string)
  default     = {}
}
