output "id" {
  description = "Azure Static Web App ID."
  value       = azurerm_static_web_app.this.id
}

output "name" {
  description = "Azure Static Web App name."
  value       = azurerm_static_web_app.this.name
}

output "default_host_name" {
  description = "Azure Static Web App default host name."
  value       = azurerm_static_web_app.this.default_host_name
}

output "url" {
  description = "Public frontend URL."
  value       = "https://${azurerm_static_web_app.this.default_host_name}"
}
