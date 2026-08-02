resource "random_string" "suffix" {
  length  = 6
  upper   = false
  numeric = true
  special = false

  keepers = {
    project_name = var.project_name
    environment  = var.environment
  }
}

locals {
  suffix = random_string.suffix.result

  common_tags = merge({
    application = "Travel Itinerary Planner"
    environment = var.environment
    managed_by  = "Terraform"
    owner       = "DIEUDONNE AKUPHE"
    repository  = "akupheaws/travel-planner-app"
  }, var.tags)

  sql_server_name            = "${var.project_name}-sql-${local.suffix}"
  static_web_app_name        = "${var.project_name}-${var.environment}-web-${local.suffix}"
  service_plan_name          = "${var.project_name}-${var.environment}-plan"
  backend_web_app_name       = "${var.project_name}-${var.environment}-api-${local.suffix}"
  key_vault_name             = "tp-${var.environment}-kv-${local.suffix}"
  backend_identity_name      = "${var.project_name}-${var.environment}-identity"
  log_analytics_name         = "${var.project_name}-${var.environment}-logs"
  application_insights_name  = "${var.project_name}-${var.environment}-insights"
}

module "resource_group" {
  source = "../../modules/resource-group"

  name     = var.resource_group_name
  location = var.location
  tags     = local.common_tags
}

module "sql_database" {
  source = "../../modules/sql-database"

  server_name          = local.sql_server_name
  database_name        = var.sql_database_name
  resource_group_name  = module.resource_group.name
  location             = module.resource_group.location
  administrator_login  = var.sql_administrator_login
  database_sku_name    = var.sql_database_sku
  max_size_gb          = var.sql_database_max_size_gb
  allow_azure_services = true
  client_ip_address    = var.sql_client_ip_address
  tags                 = local.common_tags
}

module "static_web_app" {
  source = "../../modules/static-web-app"

  name                = local.static_web_app_name
  resource_group_name = module.resource_group.name
  location            = var.static_web_app_location
  sku                 = var.static_web_app_sku
  tags                = local.common_tags
}

module "monitoring" {
  source = "../../modules/monitoring"

  workspace_name            = local.log_analytics_name
  application_insights_name = local.application_insights_name
  resource_group_name       = module.resource_group.name
  location                  = module.resource_group.location
  retention_in_days         = 30
  tags                      = local.common_tags
}

module "key_vault" {
  source = "../../modules/key-vault"

  name                                = local.key_vault_name
  managed_identity_name               = local.backend_identity_name
  resource_group_name                 = module.resource_group.name
  location                            = module.resource_group.location
  tenant_id                           = data.azurerm_client_config.current.tenant_id
  terraform_principal_object_id       = data.azurerm_client_config.current.object_id
  github_actions_principal_object_id  = var.github_actions_principal_object_id
  sql_administrator_password          = module.sql_database.administrator_password
  purge_protection_enabled            = var.key_vault_purge_protection_enabled
  tags                                = local.common_tags
}

module "app_service" {
  source = "../../modules/app-service"

  service_plan_name                       = local.service_plan_name
  web_app_name                            = local.backend_web_app_name
  resource_group_name                     = module.resource_group.name
  location                                = module.resource_group.location
  sku_name                                = var.app_service_sku
  node_version                            = var.node_version
  managed_identity_id                     = module.key_vault.managed_identity_id
  db_server                               = module.sql_database.server_fqdn
  db_name                                 = module.sql_database.database_name
  db_user                                 = module.sql_database.administrator_login
  db_password_secret_uri                  = module.key_vault.sql_password_secret_versionless_id
  allowed_origin                          = module.static_web_app.url
  application_insights_connection_string  = module.monitoring.connection_string
  tags                                    = local.common_tags
}
