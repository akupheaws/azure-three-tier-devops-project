resource "azurerm_user_assigned_identity" "backend" {
  name                = var.managed_identity_name
  location            = var.location
  resource_group_name = var.resource_group_name

  tags = merge(var.tags, {
    component = "backend-identity"
  })
}

resource "azurerm_key_vault" "this" {
  name                          = var.name
  location                      = var.location
  resource_group_name           = var.resource_group_name
  tenant_id                     = var.tenant_id
  sku_name                      = "standard"
  soft_delete_retention_days    = 7
  purge_protection_enabled      = var.purge_protection_enabled
  public_network_access_enabled = true

  tags = merge(var.tags, {
    component = "secrets"
  })
}

locals {
  principal_ids = distinct([
    var.terraform_principal_object_id,
    var.github_actions_principal_object_id,
    azurerm_user_assigned_identity.backend.principal_id,
  ])

  secret_permissions = {
    for principal_id in local.principal_ids : principal_id => (
      principal_id == var.terraform_principal_object_id
      ? ["Get", "List", "Set", "Delete", "Recover", "Purge"]
      : ["Get", "List"]
    )
  }
}

resource "azurerm_key_vault_access_policy" "principal" {
  for_each = local.secret_permissions

  key_vault_id = azurerm_key_vault.this.id
  tenant_id    = var.tenant_id
  object_id    = each.key

  secret_permissions = each.value
}

resource "azurerm_key_vault_secret" "sql_administrator_password" {
  name         = var.sql_password_secret_name
  value        = var.sql_administrator_password
  key_vault_id = azurerm_key_vault.this.id
  content_type = "Azure SQL administrator password"

  depends_on = [azurerm_key_vault_access_policy.principal]
}
