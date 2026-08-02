locals {
  always_on = !contains(["F1", "D1", "Shared"], var.sku_name)
}

resource "azurerm_service_plan" "this" {
  name                = var.service_plan_name
  resource_group_name = var.resource_group_name
  location            = var.location
  os_type             = "Linux"
  sku_name            = var.sku_name

  tags = merge(var.tags, {
    component = "backend-compute"
  })
}

resource "azurerm_linux_web_app" "this" {
  name                            = var.web_app_name
  resource_group_name             = var.resource_group_name
  location                        = var.location
  service_plan_id                 = azurerm_service_plan.this.id
  https_only                      = true
  client_affinity_enabled         = false
  key_vault_reference_identity_id = var.managed_identity_id

  identity {
    type         = "UserAssigned"
    identity_ids = [var.managed_identity_id]
  }

  site_config {
    always_on                         = local.always_on
    app_command_line                  = "npm start"
    ftps_state                        = "Disabled"
    http2_enabled                     = true
    minimum_tls_version               = "1.2"
    scm_minimum_tls_version           = "1.2"
    health_check_path                 = "/health"
    health_check_eviction_time_in_min = 5

    application_stack {
      node_version = var.node_version
    }
  }

  app_settings = {
    DB_SERVER                                  = var.db_server
    DB_USER                                    = var.db_user
    DB_PASSWORD                                = "@Microsoft.KeyVault(SecretUri=${var.db_password_secret_uri})"
    DB_NAME                                    = var.db_name
    DB_PORT                                    = "1433"
    NODE_ENV                                   = "production"
    ALLOWED_ORIGIN                             = trimsuffix(var.allowed_origin, "/")
    SCM_DO_BUILD_DURING_DEPLOYMENT             = "false"
    WEBSITE_RUN_FROM_PACKAGE                   = "1"
    WEBSITE_HEALTHCHECK_MAXPINGFAILURES        = "3"
    APPLICATIONINSIGHTS_CONNECTION_STRING      = var.application_insights_connection_string
    ApplicationInsightsAgent_EXTENSION_VERSION = "~3"
  }

  logs {
    application_logs {
      file_system_level = "Information"
    }

    detailed_error_messages = true
    failed_request_tracing  = true
  }

  tags = merge(var.tags, {
    component = "backend"
  })
}
