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

variable "github_repository" {
  type        = string
  description = "Dépôt GitHub autorisé à assumer le rôle de déploiement, au format owner/repo"

  validation {
    condition     = can(regex("^[^/]+/[^/]+$", var.github_repository))
    error_message = "github_repository doit être au format owner/repo."
  }
}

variable "instructor" {
  type = object({
    name  = string
    email = string
  })
  description = "Prof : utilisateur IAM en lecture seule ; sa clé PGP publique est dans keys/<name>.gpg"
}
