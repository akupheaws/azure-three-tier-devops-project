output "id" {
  description = "Key Vault ID."
  value       = azurerm_key_vault.this.id
}

output "name" {
  description = "Key Vault name."
  value       = azurerm_key_vault.this.name
}

output "managed_identity_id" {
  description = "Backend user assigned managed identity resource ID."
  value       = azurerm_user_assigned_identity.backend.id
}

output "managed_identity_client_id" {
  description = "Backend user assigned managed identity client ID."
  value       = azurerm_user_assigned_identity.backend.client_id
}

output "sql_password_secret_name" {
  description = "Name of the SQL password secret."
  value       = azurerm_key_vault_secret.sql_administrator_password.name
}

output "sql_password_secret_versionless_id" {
  description = "Versionless Key Vault secret URI used by App Service."
  value       = azurerm_key_vault_secret.sql_administrator_password.versionless_id
  sensitive   = true
}
