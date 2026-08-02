resource "random_string" "suffix" {
  length  = 8
  upper   = false
  numeric = true
  special = false
}

locals {
  storage_account_name = substr("${var.storage_account_prefix}${random_string.suffix.result}", 0, 24)
}

resource "azurerm_resource_group" "state" {
  name     = var.resource_group_name
  location = var.location

  tags = {
    application = "Travel Itinerary Planner"
    component   = "terraform-state"
    managed_by  = "Terraform"
    owner       = "DIEUDONNE AKUPHE"
  }
}

resource "azurerm_storage_account" "state" {
  name                            = local.storage_account_name
  resource_group_name             = azurerm_resource_group.state.name
  location                        = azurerm_resource_group.state.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  public_network_access_enabled   = true

  blob_properties {
    versioning_enabled = true

    delete_retention_policy {
      days = 7
    }

    container_delete_retention_policy {
      days = 7
    }
  }

  tags = azurerm_resource_group.state.tags
}

resource "azurerm_storage_container" "state" {
  name                  = var.container_name
  storage_account_id    = azurerm_storage_account.state.id
  container_access_type = "private"
}

resource "azurerm_role_assignment" "github_state_access" {
  scope                = azurerm_storage_account.state.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = var.github_actions_principal_object_id
  principal_type       = "ServicePrincipal"
}
