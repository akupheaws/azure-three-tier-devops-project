variable "subscription_id" {
  description = "Azure subscription ID."
  type        = string
}

variable "location" {
  description = "Azure region for the Terraform state resources."
  type        = string
  default     = "centralus"
}

variable "resource_group_name" {
  description = "Resource group for Terraform state."
  type        = string
  default     = "travel-planner-tfstate-rg"
}

variable "storage_account_prefix" {
  description = "Lowercase alphanumeric prefix used for the globally unique state storage account."
  type        = string
  default     = "tptfstate"

  validation {
    condition     = can(regex("^[a-z0-9]{3,12}$", var.storage_account_prefix))
    error_message = "storage_account_prefix must contain 3 to 12 lowercase letters or numbers."
  }
}

variable "container_name" {
  description = "Blob container used for Terraform state."
  type        = string
  default     = "tfstate"
}

variable "github_actions_principal_object_id" {
  description = "Object ID of the GitHub Actions service principal."
  type        = string
}
