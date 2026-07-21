variable "subscription_id" {
  description = "Azure Subscription ID (az account show --query id -o tsv)"
  type        = string
  default     = "456a104d-742c-45e5-bd46-22c5939d4396"
}

### FYLL INN
variable "navn" {
  description = "Ditt fornavn med kun små bokstaver, brukes som navn på ressurser"
  type        = string
}

variable "resource_group_name" {
  description = "Felles ressursgruppe"
  type        = string
  default     = "faggruppe-rg"
}

variable "location" {
  description = "Azure-region"
  type        = string
  default     = "swedencentral"
}

variable "acr_name" {
  description = "Felles Container Registry opprettet av arrangøren"
  type        = string
  default     = "faggruppeacr"
}

variable "container_apps_env_name" {
  description = "Felles Container Apps-miljø"
  type        = string
  default     = "faggruppe-env"
}
