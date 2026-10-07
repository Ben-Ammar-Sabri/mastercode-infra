output "cluster_name" {
  value = module.eks.cluster_name
}

output "cluster_endpoint" {
  value = module.eks.cluster_endpoint
}

output "vpc_id" {
  description = "À passer au chart de l'AWS Load Balancer Controller (pas d'accès IMDS depuis les pods)."
  value       = module.vpc.vpc_id
}

output "admin_cidrs" {
  value = local.admin_cidrs
}

output "kubeconfig_command" {
  value = "aws eks update-kubeconfig --region eu-west-3 --name ${module.eks.cluster_name} --profile mastercode"
}
