resource "azurerm_static_web_app" "this" {
  name                = var.name
  resource_group_name = var.resource_group_name
  location            = var.location
  sku_size            = var.sku

  lifecycle {
    ignore_changes = [
      repository_branch,
      repository_url,
    ]
  }

  tags = merge(var.tags, {
    component = "frontend"
  })
}
