module "rg" {
  source   = "../../modules/resource_group"
  name     = "${var.prefix}-${var.environment}-rg"
  location = var.location
  tags     = var.tags
}

module "network" {
  source              = "../../modules/network"
  prefix              = var.prefix
  environment         = var.environment
  location            = var.location
  resource_group_name = module.rg.name
  address_space       = var.address_space
  subnet_aks          = var.subnet_aks
  subnet_vm           = var.subnet_vm
  ssh_allowed_cidrs   = var.ssh_allowed_cidrs
  tags                = var.tags
}

module "aks" {
  source                          = "../../modules/aks"
  prefix                          = var.prefix
  environment                     = var.environment
  location                        = var.location
  resource_group_name             = module.rg.name
  subnet_aks_id                   = module.network.subnet_aks_id
  kubernetes_version              = var.kubernetes_version
  private_cluster_enabled         = var.private_cluster_enabled
  api_server_authorized_ip_ranges = var.api_server_authorized_ip_ranges
  aad_admin_group_object_ids      = var.aad_admin_group_object_ids
  tags                            = var.tags
}

module "legacy_vm" {
  source              = "../../modules/linux_vm"
  prefix              = var.prefix
  environment         = var.environment
  location            = var.location
  resource_group_name = module.rg.name
  subnet_vm_id        = module.network.subnet_vm_id
  admin_username      = var.admin_username
  ssh_public_key      = var.ssh_public_key
  tags                = var.tags
}

output "rg_name" {
  value = module.rg.name
}
output "aks_name" {
  value = module.aks.name
}
output "vm_name" {
  value = module.legacy_vm.vm_name
}
