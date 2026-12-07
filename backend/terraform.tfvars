# Denne filen inneholder mine personlige verdier
# som Terraform bruker til å konfigurere Azure.
#
# Variablene er definert i variables.tf
# og brukes i main.tf.
# ==================================================


# --------------------------------------------------
# 1. MITT KORTNAVN
# --------------------------------------------------

# Identifiserer meg som student.
# Brukes til å gi Azure-ressursene personlige navn.
kortnavn = "lhp89"


# --------------------------------------------------
# 2. SERVICE PRINCIPAL OBJECT ID
# --------------------------------------------------

# Identifiserer service principal-en som
# GitHub Actions bruker i Microsoft Azure.
#
# Jeg hentet denne ID-en med Azure CLI
# gjennom PowerShell.
#
# Terraform bruker denne ID-en til å tildele
# pipelinen tilgangsrettigheter gjennom RBAC.
#
# Dette er Object ID, IKKE Client ID.

pipeline_principal_id = "b2d0a85a-3207-4d87-927d-a85ac8a0d3e9"


# --------------------------------------------------
# 3. AZURE-REGION
# --------------------------------------------------

# Bestemmer hvor infrastrukturen opprettes.
#
# Norway East er allerede standardverdien
# i variables.tf.
#
# Derfor trenger jeg ikke aktivere denne linjen.

# location = "norwayeast"


# ==================================================
# SLUTT PÅ KONFIGURASJON
# ==================================================
