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
