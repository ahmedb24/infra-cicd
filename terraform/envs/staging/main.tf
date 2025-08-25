module "network" {
  source = "./modules/network"
  env    = var.env
}

module "aks" {
  source                     = "./modules/aks"
  env                        = var.env
  subnet_id                  = module.network.subnet_id
  log_analytics_workspace_id = module.monitoring.law_id
}

module "vm" {
  source    = "./modules/vm"
  env       = var.env
  subnet_id = module.network.subnet_id
}

module "monitoring" {
  source          = "./modules/monitoring"
  env             = var.env
  email_receivers = var.email_receivers
}
