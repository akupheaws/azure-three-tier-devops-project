output "service_plan_id" {
  description = "App Service plan resource ID."
  value       = azurerm_service_plan.this.id
}

output "web_app_id" {
  description = "Backend Web App resource ID."
  value       = azurerm_linux_web_app.this.id
}

output "web_app_name" {
  description = "Backend Web App name."
  value       = azurerm_linux_web_app.this.name
}

output "default_host_name" {
  description = "Backend Web App host name."
  value       = azurerm_linux_web_app.this.default_hostname
}

output "url" {
  description = "Public backend API URL."
  value       = "https://${azurerm_linux_web_app.this.default_hostname}"
}
