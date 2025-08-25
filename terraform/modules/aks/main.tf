resource "azurerm_kubernetes_cluster" "aks" {
  name                    = "${var.prefix}-${var.environment}-aks"
  location                = var.location
  resource_group_name     = var.resource_group_name
  dns_prefix              = "${var.prefix}-${var.environment}"
  kubernetes_version      = var.kubernetes_version
  private_cluster_enabled = var.private_cluster_enabled

  api_server_access_profile {
    authorized_ip_ranges = var.api_server_authorized_ip_ranges
  }

  identity {
    type = "SystemAssigned"
  }

  azure_active_directory_role_based_access_control {
    admin_group_object_ids = var.aad_admin_group_object_ids
    azure_rbac_enabled     = false
  }

  local_account_disabled = true

  network_profile {
    network_plugin = "azure"
    network_policy = "calico"
    dns_service_ip = var.dns_service_ip
    service_cidr   = var.service_cidr
    # docker_bridge_cidr = var.docker_bridge_cidr
    outbound_type     = var.outbound_type
    load_balancer_sku = "standard"
  }

  default_node_pool {
    name                         = "system"
    node_count                   = var.system_node_count
    vm_size                      = var.system_node_vm_size
    type                         = "VirtualMachineScaleSets"
    os_disk_size_gb              = 128
    only_critical_addons_enabled = true
    vnet_subnet_id               = var.subnet_aks_id
    orchestrator_version         = var.kubernetes_version
    upgrade_settings {
      max_surge = "33%"
    }
  }

  lifecycle {
    ignore_changes = [default_node_pool[0].node_count]
  }

  tags = var.tags
}

resource "azurerm_kubernetes_cluster_node_pool" "user" {
  name                  = "user01"
  kubernetes_cluster_id = azurerm_kubernetes_cluster.aks.id
  vm_size               = var.user_node_vm_size
  node_count            = var.user_node_count
  mode                  = "User"
  os_disk_size_gb       = 128
  vnet_subnet_id        = var.subnet_aks_id
  orchestrator_version  = var.kubernetes_version
}

output "name" {
  value = azurerm_kubernetes_cluster.aks.name
}
output "kubelet_identity_id" {
  value = azurerm_kubernetes_cluster.aks.kubelet_identity[0].object_id
}
output "resource_group" {
  value = var.resource_group_name
}
