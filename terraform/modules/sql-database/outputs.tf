output "server_id" {
  description = "Azure SQL logical server ID."
  value       = azurerm_mssql_server.this.id
}

output "server_name" {
  description = "Azure SQL logical server name."
  value       = azurerm_mssql_server.this.name
}

output "server_fqdn" {
  description = "Azure SQL logical server fully qualified domain name."
  value       = azurerm_mssql_server.this.fully_qualified_domain_name
}

output "database_id" {
  description = "Azure SQL Database ID."
  value       = azurerm_mssql_database.this.id
}

output "database_name" {
  description = "Azure SQL Database name."
  value       = azurerm_mssql_database.this.name
}

output "administrator_login" {
  description = "Azure SQL administrator login."
  value       = azurerm_mssql_server.this.administrator_login
}

output "administrator_password" {
  description = "Generated Azure SQL administrator password."
  value       = random_password.sql_admin.result
  sensitive   = true
}
