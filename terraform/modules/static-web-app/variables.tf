variable "name" {
  description = "Globally unique Azure Static Web App name."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name."
  type        = string
}

variable "location" {
  description = "Azure Static Web Apps region."
  type        = string
}

variable "sku" {
  description = "Azure Static Web Apps SKU."
  type        = string
  default     = "Free"

  validation {
    condition     = contains(["Free", "Standard"], var.sku)
    error_message = "Static Web Apps SKU must be Free or Standard."
  }
}

variable "tags" {
  description = "Tags applied to the Static Web App."
  type        = map(string)
  default     = {}
}
