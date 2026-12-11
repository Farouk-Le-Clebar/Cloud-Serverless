variable "environment" {
  type        = string
  description = "Environnement du compte AWS (dev ou prd)"

  validation {
    condition     = contains(["dev", "prd"], var.environment)
    error_message = "environment doit valoir dev ou prd."
  }
}

variable "region" {
  type        = string
  description = "Région AWS par défaut du provider"
}

variable "account_alias" {
  type        = string
  description = "Alias IAM du compte, utilisé dans l'URL de connexion à la console"
}

variable "admins" {
  type = map(object({
    email = string
  }))
  description = "Membres de l'équipe administrateurs du compte, indexés par nom d'utilisateur IAM"
}
