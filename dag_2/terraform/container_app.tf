data "azurerm_container_registry" "acr" {
  name                = var.acr_name
  resource_group_name = var.resource_group_name
}

data "azurerm_container_app_environment" "env" {
  name                = var.container_apps_env_name
  resource_group_name = var.resource_group_name
}

resource "azurerm_container_app" "app" {
  name                         = "bekk-${var.navn}"
  # Fyll inn to manglende argumenter her
  revision_mode                = "Single"
  workload_profile_name        = "Consumption"

  registry {
    server               = data.azurerm_container_registry.acr.login_server
    username             = data.azurerm_container_registry.acr.admin_username
    password_secret_name = "acr-password"
  }

  secret {
    name  = "acr-password"
    value = data.azurerm_container_registry.acr.admin_password
  }

  template {
    container {
      name   = "bekk-${var.navn}"
      # Denne KAN være noe kluss med hengende igjen fra sist, så får du feilmelding på apply-steget
      # og feilmeldingen omhandler at image ikke finnes, gi beskjed
      image  = "${data.azurerm_container_registry.acr.login_server}/${var.navn}atest:latest"
      cpu    = 0.25
      memory = "0.5Gi"
    }
  }

  ingress {
    external_enabled = true
    target_port      = 8080

    traffic_weight {
      latest_revision = true
      percentage      = 100
    }
  }
}
