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

variable "vpc_cidr" {
  type        = string
  description = "Plage CIDR du VPC"
}

variable "subnets" {
  type = map(object({
    public_cidr  = string
    private_cidr = string
  }))
  description = "Sous-réseaux par zone de disponibilité (clé = nom de la zone)"

  validation {
    condition     = length(var.subnets) >= 2
    error_message = "Il faut au moins 2 zones de disponibilité."
  }
}

variable "enable_nat" {
  type        = bool
  default     = false
  description = "NAT Gateway unique, activée en prd seulement (coût)"
}
