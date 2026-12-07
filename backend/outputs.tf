# ==================================================
# B2 - OUTPUTS FOR BOOTSTRAP-STACKEN
# ==================================================
#
# Formål:
# Hente ut informasjon om infrastrukturen
# jeg oppretter i Microsoft Azure.
#
# Dette gjør at jeg slipper å finne ressursnavn
# manuelt i Azure-portalen.
# ==================================================


# --------------------------------------------------
# 1. KEY VAULT
# --------------------------------------------------

# Henter navnet på Key Vault som er opprettet
# gjennom ressursdefinisjonen i main.tf.
#
# Dette navnet trenger jeg senere for å kunne
# referere til Key Vault i andre konfigurasjoner.

output "keyvault_name" {
  value = azurerm_key_vault.demo.name
}


# --------------------------------------------------
# 2. TERRAFORM BACKEND
# --------------------------------------------------

# Genererer konfigurasjonen for ekstern
# lagring av Terraform-state.
#
# Verdiene hentes automatisk fra Azure-ressursene
# som Terraform administrerer gjennom main.tf.
#
# <<-EOT gjør det mulig å skrive tekst
# over flere linjer. Dette kalles heredoc.
#
# ${...} setter inn verdier dynamisk.
#
# use_azuread_auth = true betyr at Terraform
# bruker Microsoft Entra ID til autentisering,
# fremfor å bruke en lagringsnøkkel.

output "backend_hcl" {
  value = <<-EOT
    resource_group_name  = "${azurerm_resource_group.backend.name}"
    storage_account_name = "${azurerm_storage_account.state.name}"
    container_name       = "${azurerm_storage_container.tfstate.name}"
    use_azuread_auth     = true
  EOT
}
