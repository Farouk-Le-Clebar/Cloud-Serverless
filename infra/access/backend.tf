terraform {
  # Configuration par environnement : terraform init -backend-config=backends/<env>.hcl
  backend "s3" {}
}
