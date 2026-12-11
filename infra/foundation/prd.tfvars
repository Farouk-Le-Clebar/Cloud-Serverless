environment = "prd"
region      = "eu-west-3"

vpc_cidr   = "10.1.0.0/16"
enable_nat = true

subnets = {
  "eu-west-3a" = {
    public_cidr  = "10.1.0.0/24"
    private_cidr = "10.1.16.0/20"
  }
  "eu-west-3b" = {
    public_cidr  = "10.1.1.0/24"
    private_cidr = "10.1.32.0/20"
  }
}
