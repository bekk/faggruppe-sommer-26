output "app_url" {
  description = "URL til Container App-en din"
  value       = "https://${azurerm_container_app.app.ingress[0].fqdn}"
}
