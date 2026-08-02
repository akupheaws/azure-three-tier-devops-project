variable "name" {
  description = "Globally unique Key Vault name."
  type        = string
}

variable "managed_identity_name" {
  description = "Name of the user assigned identity used by the backend."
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

variable "tenant_id" {
  description = "Microsoft Entra tenant ID."
  type        = string
}

variable "terraform_principal_object_id" {
  description = "Object ID of the identity currently running Terraform."
  type        = string
}

variable "github_actions_principal_object_id" {
  description = "Object ID of the GitHub Actions service principal."
  type        = string
}

variable "sql_administrator_password" {
  description = "Generated Azure SQL administrator password."
  type        = string
  sensitive   = true
}

variable "sql_password_secret_name" {
  description = "Key Vault secret name for the SQL administrator password."
  type        = string
  default     = "sql-administrator-password"
}

variable "purge_protection_enabled" {
  description = "Enable Key Vault purge protection. Recommended for production environments."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags applied to Key Vault and managed identity resources."
  type        = map(string)
  default     = {}
}
