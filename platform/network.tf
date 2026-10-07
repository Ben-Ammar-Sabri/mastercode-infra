# 2 zones (minimum EKS). Nœuds dans les sous-réseaux privés, sortie par une
# seule NAT Gateway ; l'ALB dans les sous-réseaux publics.
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "6.7.3"

  name = var.name
  cidr = "10.20.0.0/16"
  azs  = ["eu-west-3a", "eu-west-3b"]

  private_subnets = ["10.20.0.0/20", "10.20.16.0/20"]
  public_subnets  = ["10.20.128.0/24", "10.20.129.0/24"]

  enable_nat_gateway = true
  single_nat_gateway = true

  # Sous-réseaux où l'AWS Load Balancer Controller place les ALB.
  public_subnet_tags  = { "kubernetes.io/role/elb" = "1" }
  private_subnet_tags = { "kubernetes.io/role/internal-elb" = "1" }
}
