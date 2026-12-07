# ==================================================
# B2 - BOOTSTRAP-STACK
# ==================================================
# Formål:
# Opprette grunnleggende infrastruktur i Azure
# for Terraform og GitHub Actions.
#
# Infrastrukturen består av:
# - Resource Group
# - Storage Account
# - Storage Container
# - Key Vault
# - RBAC (rollebasert tilgangsstyring)
# ==================================================


# --------------------------------------------------
# 1. TERRAFORM OG PROVIDER
# --------------------------------------------------

terraform {

  # Krever Terraform versjon 1.16.0 eller nyere.
  required_version = ">= 1.16.0"

  # Definerer hvilke providers Terraform trenger.
  required_providers {
    azurerm = {

      # Bruker HashiCorps offisielle Azure-provider.
      source = "hashicorp/azurerm"

      # Tillater versjon 5.4 og nyere 5.x-versjoner,
      # men ikke versjon 6.0.
      version = "~> 5.4"
    }
  }
}


# Konfigurerer forbindelsen mellom Terraform og Azure.
provider "azurerm" {

  # Bruker standardinnstillingene til AzureRM.
  features {}

  # Registrerer nødvendige ressurstilbydere i Azure.
  # Storage brukes til lagring av Terraform-state.
  # KeyVault brukes til sikker lagring av hemmeligheter.
  resource_providers_to_register = [
    "Microsoft.Storage",
    "Microsoft.KeyVault"
  ]
}


# --------------------------------------------------
# 2. INFORMASJON OM INNLOGGET BRUKER
# --------------------------------------------------

# Henter informasjon om identiteten som kjører
# Terraform, blant annet Tenant ID og Object ID.
#
# Når jeg kjører Terraform lokalt med min Azure CLI-
# pålogging, brukes normalt min egen Azure-identitet.

data "azurerm_client_config" "current" {}


# --------------------------------------------------
# 3. FELLES TAGS
# --------------------------------------------------

# Tags er merkelapper som gjør det enklere å
# identifisere, organisere og administrere ressurser.

locals {
  tags = {

    # Identifiserer hvem ressursene tilhører.
    student = var.kortnavn

    # Identifiserer undervisningsfaget.
    course = "iac"

    # Merker ressursene som noe vi ønsker å beholde.
    # Dette er en merkelapp, ikke en teknisk
    # beskyttelse mot sletting.
    keep = "true"
  }
}


# --------------------------------------------------
# 4. RESOURCE GROUP
# --------------------------------------------------

# Oppretter en ressursgruppe som samler
# infrastrukturen vår på ett sted.

resource "azurerm_resource_group" "backend" {

  # Kortnavnet gjør ressursgruppen personlig.
  # Eksempel: rg-demo-backend-lhp89
  name = "rg-demo-backend-${var.kortnavn}"

  # Azure-regionen hentes fra en variabel.
  location = var.location

  # Bruker de felles merkelappene.
  tags = local.tags
}


# --------------------------------------------------
# 5. STORAGE ACCOUNT
# --------------------------------------------------

# Oppretter en lagringskonto for Terraform-state.
#
# Terraform-state holder oversikt over ressursene
# Terraform har opprettet og administrerer.

resource "azurerm_storage_account" "state" {

  # Navnet må være globalt unikt i Azure.
  # Eksempel: stdemolhp89
  name = "stdemo${var.kortnavn}"

  # Plasserer lagringskontoen i ressursgruppen
  # som vi opprettet tidligere.
  resource_group_name = azurerm_resource_group.backend.name

  # Bruker samme region som ressursgruppen.
  location = azurerm_resource_group.backend.location

  # Standard lagringsnivå.
  account_tier = "Standard"

  # LRS = Locally Redundant Storage.
  # Data kopieres innenfor samme fysiske lokasjon.
  account_replication_type = "LRS"

  # Krever minimum TLS 1.2 for sikker kommunikasjon.
  min_tls_version = "TLS1_2"

  # Hindrer anonym offentlig tilgang til blobs
  # og containere i lagringskontoen.
  allow_nested_items_to_be_public = false

  # Legger til felles merkelapper.
  tags = local.tags

  # Innstillinger for Blob Storage.
  blob_properties {

    # Beholder tidligere versjoner av filer.
    # Nyttig dersom Terraform-state blir overskrevet.
    versioning_enabled = true

    # Beholder slettede blobs i syv dager.
    # Gir mulighet for gjenoppretting.
    delete_retention_policy {
      days = 7
    }
  }
}


# --------------------------------------------------
# 6. STORAGE CONTAINER
# --------------------------------------------------

# Oppretter containeren der Terraform-state
# senere kan lagres.

resource "azurerm_storage_container" "tfstate" {

  # Navnet på containeren.
  name = "tfstate"

  # Kobler containeren til lagringskontoen.
  storage_account_id = azurerm_storage_account.state.id

  # Hindrer anonym offentlig tilgang.
  container_access_type = "private"
}


# --------------------------------------------------
# 7. AZURE KEY VAULT
# --------------------------------------------------

# Key Vault brukes til sikker lagring av blant annet:
# - Passord
# - API-nøkler
# - Hemmeligheter (secrets)
#
# Da slipper vi å legge hemmeligheter direkte i koden.

resource "azurerm_key_vault" "demo" {

  # Personlig navn på Key Vault.
  name = "kv-demo-${var.kortnavn}"

  # Bruker samme region som ressursgruppen.
  location = azurerm_resource_group.backend.location

  # Plasserer Key Vault i ressursgruppen vår.
  resource_group_name = azurerm_resource_group.backend.name

  # Kobler Key Vault til skolens Entra-tenant.
  tenant_id = data.azurerm_client_config.current.tenant_id

  # Bruker standard tjenestenivå.
  sku_name = "standard"

  # Bruker RBAC til tilgangsstyring.
  rbac_authorization_enabled = true

  # Beholder slettet Key Vault i syv dager
  # med mulighet for gjenoppretting.
  soft_delete_retention_days = 7

  # Permanent sletting er ikke blokkert av
  # purge protection. Dette er lærerens demooppsett.
  purge_protection_enabled = false

  # Bruker felles merkelapper.
  tags = local.tags
}


# --------------------------------------------------
# 8. RBAC - MINE PERSONLIGE TILGANGSRETTIGHETER
# --------------------------------------------------
#
# RBAC = Role-Based Access Control.
#
# Control plane:
# Administrere selve Azure-ressursene.
#
# Data plane:
# Administrere eller lese data inne i ressursene.
# --------------------------------------------------


# Gir den innloggede identiteten Contributor-rollen
# på ressursgruppen.
#
# Rollen gir tilgang til å administrere ressurser,
# men gir ikke i seg selv rett til å tildele roller.

resource "azurerm_role_assignment" "meg_contributor" {
  scope                = azurerm_resource_group.backend.id
  role_definition_name = "Contributor"
  principal_id         = data.azurerm_client_config.current.object_id
}


# Gir den innloggede identiteten tilgang til å
# lese, skrive og slette blobs i lagringskontoen.
# Dette er nødvendig for administrasjon av state.

resource "azurerm_role_assignment" "meg_blob" {
  scope                = azurerm_storage_account.state.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = data.azurerm_client_config.current.object_id
}


# Gir den innloggede identiteten tilgang til
# å administrere hemmeligheter i Key Vault.

resource "azurerm_role_assignment" "meg_kv" {
  scope                = azurerm_key_vault.demo.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = data.azurerm_client_config.current.object_id
}


# --------------------------------------------------
# 9. RBAC - GITHUB ACTIONS / PIPELINE
# --------------------------------------------------
#
# GitHub Actions bruker en egen identitet i Azure,
# kalt Service Principal.
#
# Object ID-en hentet jeg tidligere med Azure CLI.
#
# Verdien skal ligge i terraform.tfvars og
# hentes gjennom var.pipeline_principal_id.
# --------------------------------------------------


# Gir pipelinen tilgang til å administrere
# Azure-ressurser i ressursgruppen.

resource "azurerm_role_assignment" "pipeline_contributor" {
  scope                = azurerm_resource_group.backend.id
  role_definition_name = "Contributor"
  principal_id         = var.pipeline_principal_id
}


# Gir pipelinen tilgang til å lese og skrive
# Terraform-state i lagringskontoen.

resource "azurerm_role_assignment" "pipeline_blob" {
  scope                = azurerm_storage_account.state.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = var.pipeline_principal_id
}


# Gir pipelinen tilgang til å lese hemmeligheter
# fra Key Vault.
#
# Pipelinen får ikke samme tilgang til å administrere
# hemmeligheter som min personlige bruker.
#
# Dette følger prinsippet om minste privilegium.

resource "azurerm_role_assignment" "pipeline_kv" {
  scope                = azurerm_key_vault.demo.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = var.pipeline_principal_id
}
