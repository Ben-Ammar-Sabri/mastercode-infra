module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "21.26.0"

  name               = var.name
  kubernetes_version = var.kubernetes_version

  vpc_id                   = module.vpc.vpc_id
  subnet_ids               = module.vpc.private_subnets
  control_plane_subnet_ids = module.vpc.private_subnets

  # API joignable depuis Internet seulement depuis admin_cidrs (+ depuis le VPC).
  endpoint_public_access       = true
  endpoint_public_access_cidrs = local.admin_cidrs
  endpoint_private_access      = true

  # Droits par access entries (pas d'aws-auth ConfigMap) ; sabri-admin = admin du cluster.
  authentication_mode                      = "API"
  enable_cluster_creator_admin_permissions = true

  # Droits AWS des pods par EKS Pod Identity, pas d'IRSA.
  enable_irsa = false

  # Pas de clé KMS dédiée : EKS chiffre déjà les données de l'API (dont les
  # Secrets) avec une clé gérée par AWS.
  create_kms_key    = false
  encryption_config = null

  # Journaux d'audit du plan de contrôle (qui a fait quoi sur l'API).
  enabled_log_types                      = ["audit", "authenticator"]
  cloudwatch_log_group_retention_in_days = 7

  addons = {
    vpc-cni = {
      before_compute = true
      # Applique les NetworkPolicies (brique 13).
      configuration_values = jsonencode({ enableNetworkPolicy = "true" })
    }
    eks-pod-identity-agent = {
      before_compute = true
    }
    coredns    = {}
    kube-proxy = {}
    aws-ebs-csi-driver = {
      pod_identity_association = [{
        role_arn        = module.ebs_csi_pod_identity.iam_role_arn
        service_account = "ebs-csi-controller-sa"
      }]
    }
  }

  eks_managed_node_groups = {
    default = {
      ami_type       = "AL2023_x86_64_STANDARD"
      capacity_type  = var.node_capacity_type
      instance_types = var.node_instance_types

      min_size     = 2
      max_size     = 3
      desired_size = 2
    }
  }
}
