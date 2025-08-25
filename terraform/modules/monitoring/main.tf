resource "azurerm_log_analytics_workspace" "law" {
  name                = "finserve-${var.env}-law"
  location            = data.azurerm_resource_group.rg.location
  resource_group_name = data.azurerm_resource_group.rg.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
}

# Action Group for email notifications
resource "azurerm_monitor_action_group" "ag" {
  name                = "finserve-${var.env}-ag"
  resource_group_name = data.azurerm_resource_group.rg.name
  short_name          = "finserve${var.env}"

  dynamic "email_receiver" {
    for_each = var.email_receivers
    content {
      name          = "email-${email_receiver.value}"
      email_address = email_receiver.value
    }
  }
}

# VM CPU alert
resource "azurerm_monitor_metric_alert" "vm_cpu_high" {
  name                 = "finserve-${var.env}-vm-cpu-high"
  resource_group_name  = data.azurerm_resource_group.rg.name
  scopes               = ["/subscriptions/${data.azurerm_client_config.current.subscription_id}/resourceGroups/${data.azurerm_resource_group.rg.name}"]
  description          = "VM CPU > 80% for 15m"
  severity             = 2
  frequency            = "PT5M"
  window_size          = "PT15M"
  target_resource_type = "Microsoft.Compute/virtualMachines"

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachines"
    metric_name      = "Percentage CPU"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 80
  }

  action {
    action_group_id = azurerm_monitor_action_group.ag.id
  }
}


# AKS node not ready (using Scheduled Query alert via KQL on InsightsMetrics)
resource "azurerm_monitor_scheduled_query_rules_alert_v2" "aks_node_notready" {
  name                 = "finserve-${var.env}-aks-node-notready"
  resource_group_name  = data.azurerm_resource_group.rg.name
  location             = data.azurerm_resource_group.rg.location
  description          = "AKS nodes NotReady detected"
  severity             = 2
  evaluation_frequency = "PT5M"
  window_duration      = "PT5M"
  scopes               = [azurerm_log_analytics_workspace.law.id]
  criteria {
    query                   = <<-KQL
      KubeNodeInventory
      | where ClusterName =~ "finserve-${var.env}-aks"
      | where Status !~ "Ready"
      | summarize count() by Computer, Status
      | where count_ > 0
    KQL
    time_aggregation_method = "Count"
    operator                = "GreaterThan"
    threshold               = 0
  }
  action {
    action_groups = [azurerm_monitor_action_group.ag.id]
  }
}

# Pod restarts high
resource "azurerm_monitor_scheduled_query_rules_alert_v2" "aks_pod_restarts" {
  name                 = "finserve-${var.env}-aks-pod-restarts"
  resource_group_name  = data.azurerm_resource_group.rg.name
  location             = data.azurerm_resource_group.rg.location
  severity             = 3
  evaluation_frequency = "PT5M"
  window_duration      = "PT10M"
  scopes               = [azurerm_log_analytics_workspace.law.id]
  criteria {
    query                   = <<-KQL
      KubePodInventory
      | where ClusterName =~ "finserve-${var.env}-aks"
      | summarize restarts = sum(RestartCount) by Pod, Namespace, ClusterName, bin(TimeGenerated, 10m)
      | where restarts > 5
    KQL
    time_aggregation_method = "Count"
    operator                = "GreaterThan"
    threshold               = 0
  }
  action { action_groups = [azurerm_monitor_action_group.ag.id] }
}

# Azure Managed Grafana
resource "azurerm_dashboard_grafana" "mg" {
  name                  = "finserve-${var.env}-grafana"
  resource_group_name   = data.azurerm_resource_group.rg.name
  location              = data.azurerm_resource_group.rg.location
  sku                   = "Standard"
  grafana_major_version = 9
  identity {
    type = "SystemAssigned"
  }
}

# Azure Portal Dashboard (for ops without k8s knowledge)
resource "azurerm_portal_dashboard" "ops" {
  name                 = "finserve-${var.env}-ops"
  resource_group_name  = data.azurerm_resource_group.rg.name
  location             = data.azurerm_resource_group.rg.location
  dashboard_properties = file("${path.module}/portal-dashboard.json")
  tags                 = { environment = var.env }
}
