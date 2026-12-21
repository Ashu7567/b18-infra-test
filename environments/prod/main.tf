module "resource_groups" {
  source          = "../../modules/azure_resource_group"
  resource_groups = var.rgs
}

module "storage_accounts" {
  depends_on       = [module.resource_groups]
  source           = "../../modules/azurerm_storage"
  storage_accounts = var.storage_accounts
}
