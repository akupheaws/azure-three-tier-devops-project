output "tfstate_resource_group" {
  description = "Terraform state resource group."
  value       = azurerm_resource_group.state.name
}

output "tfstate_storage_account" {
  description = "Terraform state storage account."
  value       = azurerm_storage_account.state.name
}

output "tfstate_container" {
  description = "Terraform state container."
  value       = azurerm_storage_container.state.name
}

output "github_repository_variables" {
  description = "Values to add as GitHub Actions repository variables."
  value = {
    TFSTATE_RESOURCE_GROUP  = azurerm_resource_group.state.name
    TFSTATE_STORAGE_ACCOUNT = azurerm_storage_account.state.name
    TFSTATE_CONTAINER       = azurerm_storage_container.state.name
    TFSTATE_KEY             = "travel-planner/dev.tfstate"
  }
}
