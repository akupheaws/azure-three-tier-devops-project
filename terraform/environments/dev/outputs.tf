output "resource_group_name" {
  description = "Application resource group name."
  value       = module.resource_group.name
}

output "backend_web_app_name" {
  description = "Backend Azure App Service name."
  value       = module.app_service.web_app_name
}

output "backend_url" {
  description = "Backend API URL."
  value       = module.app_service.url
}

output "backend_health_url" {
  description = "Backend health endpoint."
  value       = "${module.app_service.url}/health"
}

output "frontend_static_web_app_name" {
  description = "Frontend Azure Static Web App name."
  value       = module.static_web_app.name
}

output "frontend_url" {
  description = "Frontend application URL."
  value       = module.static_web_app.url
}

output "sql_server_name" {
  description = "Azure SQL logical server name."
  value       = module.sql_database.server_name
}

output "sql_server_fqdn" {
  description = "Azure SQL logical server fully qualified domain name."
  value       = module.sql_database.server_fqdn
}

output "sql_database_name" {
  description = "Azure SQL Database name."
  value       = module.sql_database.database_name
}

output "sql_administrator_login" {
  description = "Azure SQL administrator login."
  value       = module.sql_database.administrator_login
}

output "key_vault_name" {
  description = "Key Vault containing the generated SQL password."
  value       = module.key_vault.name
}

output "sql_password_secret_name" {
  description = "Key Vault secret name containing the SQL password."
  value       = module.key_vault.sql_password_secret_name
}
