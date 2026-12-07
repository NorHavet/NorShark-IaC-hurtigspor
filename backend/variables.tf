# ==================================================
# B2 - VARIABLER FOR BOOTSTRAP-STACKEN
# ==================================================
#
# Formål:
# Definere variablene som brukes i main.tf.
#
# Variabler gjør at jeg kan gjenbruke koden
# uten å endre selve ressursdefinisjonene.
#
# De personlige verdiene mine legges i
# terraform.tfvars.
# ==================================================


# --------------------------------------------------
# 1. KORTNAVN
# --------------------------------------------------

# Mitt personlige kortnavn i undervisningen.
# Brukes til å gi Azure-ressursene unike navn.

variable "kortnavn" {

  # String betyr at verdien er en tekststreng.
  type = string

  # Kontrollerer at kortnavnet følger kravene.
  validation {

    # Regulært uttrykk (Regex):
    # ^        = starten på teksten
    # [a-z0-9] = små bokstaver og tall
    # {3,8}    = minimum 3 og maksimum 8 tegn
    # $        = slutten på teksten
    #
    # can() kontrollerer om uttrykket kan
    # evalueres uten feil.

    condition = can(regex("^[a-z0-9]{3,8}$", var.kortnavn))

    # Feilmeldingen som vises dersom
    # kortnavnet ikke oppfyller kravene.

    error_message = "kortnavn må være 3-8 tegn, kun små bokstaver og tall."
  }
}


# --------------------------------------------------
# 2. AZURE-REGION
# --------------------------------------------------

# Bestemmer hvilken geografisk Azure-region
# ressursene mine skal opprettes i.

variable "location" {

  # Regionen angis som en tekststreng.
  type = string

  # Standardverdien er Norway East.
  # Denne brukes dersom jeg ikke oppgir
  # en annen verdi i terraform.tfvars.

  default = "norwayeast"

  # Kontrollerer at jeg velger en av
  # regionene som læreren har tillatt.

  validation {

    # contains() undersøker om verdien
    # finnes i listen over tillatte regioner.

    condition = contains(
      ["norwayeast", "westeurope", "northeurope", "uksouth"],
      var.location
    )

    # Feilmelding dersom regionen ikke er tillatt.

    error_message = "location må være en av: norwayeast, westeurope, northeurope, uksouth."
  }
}


# --------------------------------------------------
# 3. SERVICE PRINCIPAL OBJECT ID
# --------------------------------------------------

# Identifiserer service principal-en som
# GitHub Actions bruker til Azure-pålogging.
#
# Terraform bruker denne ID-en når pipelinen
# skal tildeles tilgangsrettigheter (RBAC).
#
# Dette er Object ID, IKKE Application Client ID.
#
# Jeg hentet denne verdien tidligere
# ved hjelp av Azure CLI i PowerShell.

variable "pipeline_principal_id" {

  # Beskrivelse av hva variabelen forventer.
  description = "OBJECT-ID til service principal-en, ikke client-ID."

  # Object ID angis som en tekststreng.
  type = string
}
