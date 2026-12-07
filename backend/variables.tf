variable "kortnavn" {
  type = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,8}$", var.kortnavn))
    error_message = "kortnavn må være 3-8 tegn, kun små bokstaver og tall."
  }
}

variable "location" {
  type    = string
  default = "norwayeast"

  validation {
    condition     = contains(["norwayeast", "westeurope", "northeurope", "uksouth"], var.location)
    error_message = "location må være en av: norwayeast, westeurope, northeurope, uksouth."
  }
}

variable "pipeline_principal_id" {
  description = "OBJECT-ID til service principal-en, ikke client-ID."
  type        = string
}
