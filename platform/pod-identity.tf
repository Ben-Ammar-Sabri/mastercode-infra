# Rôles IAM des pods qui appellent l'API AWS (moindre privilège : politiques
# fournies par le module pour ces deux composants seulement).

# Driver EBS : crée et attache les volumes des PVC. L'association est faite
# par l'add-on (voir eks.tf).
module "ebs_csi_pod_identity" {
  source  = "terraform-aws-modules/eks-pod-identity/aws"
  version = "2.9.0"

  name                      = "${var.name}-ebs-csi"
  attach_aws_ebs_csi_policy = true
}

# AWS Load Balancer Controller : crée l'ALB à partir des Ingress. Le
# contrôleur lui-même est déployé par Argo CD (brique 19b) dans kube-system,
# avec ce ServiceAccount.
module "lbc_pod_identity" {
  source  = "terraform-aws-modules/eks-pod-identity/aws"
  version = "2.9.0"

  name                            = "${var.name}-lb-controller"
  attach_aws_lb_controller_policy = true

  associations = {
    controller = {
      cluster_name    = module.eks.cluster_name
      namespace       = "kube-system"
      service_account = "aws-load-balancer-controller"
    }
  }
}

# external-dns (mode domaine seulement) : crée et supprime les enregistrements
# Route 53 qui pointent vers l'ALB, d'après les hôtes des Ingress. Écriture
# limitée à la zone du domaine. Le contrôleur est déployé par Argo CD
# (bootstrap/eks/external-dns.yaml) dans kube-system, avec ce ServiceAccount.
module "external_dns_pod_identity" {
  source  = "terraform-aws-modules/eks-pod-identity/aws"
  version = "2.9.0"
  count   = var.use_domain ? 1 : 0

  name                          = "${var.name}-external-dns"
  attach_external_dns_policy    = true
  external_dns_hosted_zone_arns = [data.terraform_remote_state.dns[0].outputs.zone_arn]

  associations = {
    controller = {
      cluster_name    = module.eks.cluster_name
      namespace       = "kube-system"
      service_account = "external-dns"
    }
  }
}
