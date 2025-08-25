output "law_id" {
  value = azurerm_log_analytics_workspace.law.id
}
output "grafana_url" {
  value = azurerm_dashboard_grafana.mg.endpoint
}
